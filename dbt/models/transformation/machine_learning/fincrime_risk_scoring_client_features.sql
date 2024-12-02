-- fincrime_risk_scoring_client_features.sql

{{ config(
    materialized = 'table',
    schema = 'machine_learning',
    tags = ['daily']
) }}

with cdd1_screenings as (
    select
        profile_id,
        case
            when status = 'approved' then -1
            when status = 'rejected' then 1
            else 0
        end as score_cdd1_status
    from
        {{ ref('stg_deel_public__cdd1_screenings') }}
    qualify row_number() over (partition by profile_id order by created_at desc) = 1
),

cdd2_screenings as (
    select
        profile_id,
        case
            when status = 'approved' then -1
            when status = 'rejected' then 1
            else 0
        end as score_cdd2_status
    from
        {{ ref('stg_deel_public__cdd2_screenings') }}
    qualify row_number() over (partition by profile_id order by created_at desc) = 1
),

invoices as (
    select *
    from {{ ref('int_refund_statements') }}


    union all

    select *
    from {{ ref('int_payment_statements') }}

    union all

    select *
    from {{ ref('int_credit_notes') }}

    union all

    select *
    from {{ ref('int_child_invoices') }}
),

profile_info as (
    select
        profile_id,
        case
            when first_time_invoice_review_status = 'approved' then -1
            when first_time_invoice_review_status = 'rejected' then 1
            else 0
        end as score_first_invoice_review
    from
        {{ ref('int_profile') }}
    where
        profile_type = 'client'
),

-- contracts_info as ( -- coalesce with -1
--     select
--         client_profile_id,
--         1 as has_rejected_contract
--     from
--         {{ ref('int_contracts') }}
--     where
--         client_profile_id is not null and status in ('canceled', 'rejected')
--     group by
--         client_profile_id
-- )

contracts_info as (
    select
        client_profile_id as profile_id,
        sum(case when status in ('canceled', 'rejected') then 1 else 0 end) as number_of_aborted_contracts,
        sum(case when status = 'in_progress' then 1 else 0 end) as number_of_active_contracts,
        count(status) as total_number_of_contracts
    from
        {{ ref('int_contracts') }}
    group by
        client_profile_id
),

payment_methods as (
    select
        profile_id,
        count(distinct payment_method) as number_of_payment_methods, -- distinct because there are duplicates due to payload
        max(case
            when payment_method in ('stripe_card', 'stripe_ach', 'stripe_sepa_debit', 'stripe_bacs_debit', 'go_cardless', 'go_cardless_becs') then 1
            when payment_method in ('transferwise', 'coinbase', 'brex') then 0.5
            when payment_method in ('bank_transfer', 'merury_wire') then -1
            else 0
        end) as score_payment_methods_risk
    from
        {{ ref('stg_deel_public__payment_methods') }}
    where
        profile_id is not null and is_active = true
    group by
        profile_id
),

invoice_info as (
    select
        i.profile_id,
        -- Periodic automation rule
        min(case when i.automation_rule_id is not null and i.issued_at > dateadd(month, -1, current_date()) then -0.33 else 0 end)
            as has_automation_rule_last_month,
        min(case when i.automation_rule_id is not null and i.issued_at > dateadd(month, -6, current_date()) then -0.33 else 0 end)
            as has_automation_rule_last_6months,
        min(case when i.automation_rule_id is not null then -0.33 else 0 end) as has_automation_rule_lifetime,
        -- Periodic Failed
        max(case when i.status = 'failed' and i.issued_at > dateadd(month, -1, current_date()) then 0.33 else 0 end) as has_failed_last_month,
        max(case when i.status = 'failed' and i.issued_at > dateadd(month, -6, current_date()) then 0.33 else 0 end) as has_failed_last_6months,
        max(case when i.status = 'failed' then 0.33 else 0 end) as has_failed_lifetime,
        -- Periodic Canceled
        max(case when i.status = 'canceled' and i.issued_at > dateadd(month, -1, current_date()) then 0.33 else 0 end) as has_canceled_last_month,
        max(case when i.status = 'canceled' and i.issued_at > dateadd(month, -6, current_date()) then 0.33 else 0 end) as has_canceled_last_6months,
        max(case when i.status = 'canceled' then 0.33 else 0 end) as has_canceled_lifetime,
        -- Counts
        sum(case when i.status = 'paid' then 1 else 0 end) as number_of_paid_invoices,
        sum(case when i.status = 'failed' then 1 else 0 end) as number_of_failed_invoices,
        sum(case when i.status = 'canceled' then 1 else 0 end) as number_of_canceled_invoices,
        count(i.status) as total_number_of_invoices,
        sum(case when i.status = 'paid' and i.issued_at < dateadd(month, -1, current_date()) then 1 else 0 end) as successful_payments_last_month, -- do 1 / -1 for signal
        sum(case when i.due_date is not null then 1 else 0 end) as number_of_dued_payments,
        sum(case when i.charge_back is not null then 1 else 0 end) as number_of_chargebacks,
        sum(case when oc.invoice_id is not null and i.amount_usd > 7000 then 1 else 0 end) as number_of_large_offcycles,
        min(case when i.status = 'paid' then i.issued_at end) as first_successfull_payment
    from
        {{ ref('int_payment_statements') }} as i
        left join
            {{ ref('stg_deel_public__off_cycles') }} as oc
            on i.invoice_id = oc.invoice_id
    group by
        i.profile_id
),

monthly_invoice_info as (
    select
        profile_id,
        to_char(issued_at, 'YYYY-MM') as year_month,
        count(case when status = 'paid' then 1 end) as monthly_number_of_success_payments
    from
        invoices
    where
        issued_at > dateadd(month, -4, current_date())
    group by
        profile_id,
        year_month
),

monthly_invoice_info_aggregated as (
    select
        profile_id,
        avg(monthly_number_of_success_payments) as average_monthly_successful_payments
    from
        monthly_invoice_info
    group by
        profile_id
)

select
    prs.profile_id,
    prs.is_blocked,
    prs.number_of_steps_completed,
    prs.score_recent,
    prs.score_login_recent,
    prs.citizen_country_risk,
    prs.num_of_duplicate_ic,
    prs.num_of_duplicate_eor,
    prs.score_admin_tag,
    prs.score_kyc_status,
    prs.onboarding_current_step,
    prs.used_risky_payment_method_last_7_months,
    prs.score_client_kyc,
    -- prs.num_of_active_contracts,
    prs.score_failed_charge_back_last_7_months,
    prs.score_ever_blocked,
    prs.score_changed_email_last_week,
    prs.score_changed_password_last_week,
    prs.score_changed_name_after_kyc,
    coalesce(cdd1.score_cdd1_status, 0) as score_cdd1_status,
    coalesce(cdd2.score_cdd2_status, 0) as score_cdd2_status,
    coalesce(pi.score_first_invoice_review, 0) as score_first_invoice_review,
    coalesce(ac.number_of_aborted_contracts, 0) as number_of_aborted_contracts,
    coalesce(ac.number_of_active_contracts, 0) as number_of_active_contracts,
    coalesce(ac.total_number_of_contracts, 0) as total_number_of_contracts,
    coalesce(pm.number_of_payment_methods, 0) as number_of_payment_methods,
    coalesce(pm.score_payment_methods_risk, 0) as score_payment_methods_risk,
    coalesce(ii.has_automation_rule_last_month, 0) as has_automation_rule_last_month,
    coalesce(ii.has_automation_rule_last_6months, 0) as has_automation_rule_last_6months,
    coalesce(ii.has_automation_rule_lifetime, 0) as has_automation_rule_lifetime,
    coalesce(ii.has_failed_last_month, 0) as has_failed_last_month,
    coalesce(ii.has_failed_last_6months, 0) as has_failed_last_6months,
    coalesce(ii.has_failed_lifetime, 0) as has_failed_lifetime,
    coalesce(ii.has_canceled_last_month, 0) as has_canceled_last_month,
    coalesce(ii.has_canceled_last_6months, 0) as has_canceled_last_6months,
    coalesce(ii.has_canceled_lifetime, 0) as has_canceled_lifetime,
    coalesce(ii.number_of_paid_invoices, 0) as number_of_paid_invoices,
    coalesce(ii.number_of_failed_invoices, 0) as number_of_failed_invoices,
    coalesce(ii.number_of_canceled_invoices, 0) as number_of_canceled_invoices,
    coalesce(ii.total_number_of_invoices, 0) as total_number_of_invoices,
    coalesce(ii.successful_payments_last_month, 0) as successful_payments_last_month,
    coalesce(ii.number_of_dued_payments, 0) as number_of_dued_payments,
    coalesce(ii.number_of_chargebacks, 0) as number_of_chargebacks,
    coalesce(ii.number_of_large_offcycles, 0) as number_of_large_offcycles,
    ii.first_successfull_payment,
    coalesce(mii.average_monthly_successful_payments, 0) as average_monthly_successful_payments
from
    {{ ref('fincrime_profile_risk_scoring_features') }} as prs
    left join cdd1_screenings as cdd1 on prs.profile_id = cdd1.profile_id
    left join cdd2_screenings as cdd2 on prs.profile_id = cdd2.profile_id
    left join profile_info as pi on prs.profile_id = pi.profile_id
    left join contracts_info as ac on prs.profile_id = ac.profile_id
    left join payment_methods as pm on prs.profile_id = pm.profile_id
    left join invoice_info as ii on prs.profile_id = ii.profile_id
    left join monthly_invoice_info_aggregated as mii on prs.profile_id = mii.profile_id
where prs.profile_type = 'client'
