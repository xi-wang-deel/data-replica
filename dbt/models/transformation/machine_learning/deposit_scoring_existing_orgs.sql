{{ config(
    materialized = 'table',
    schema = 'machine_learning',
    tags = ['ml']
) }}

with org_monthly_analysis as (
    select
        organization_id,
        analysed_month,
        final_churn_month,
        org_activity_type,
        org_activity_type_lag,
        churned_short,
        churned_long,
        first_invoice_paid_at,
        last_invoice_paid_at,
        org_deel_created_at,
        org_type,
        org_size_segment,
        org_industry,
        billing_country_code,
        has_sf_data,
        country_code,
        total_entities,
        total_company_entities,
        month_tenure,
        days_since_last_invoice_paid,
        total_invoices as total_paid_invoices,
        invoices_paid_lag_1,
        invoices_paid_lag_2,
        invoices_paid_lag_3,
        invoice_paid_3_months,
        invoices_paid_6_months,
        invoices_paid_12_months,
        real_invoices_amount_lag_1,
        real_invoices_amount_lag_2,
        real_invoices_amount_lag_3,
        real_invoices_amount_3_months,
        real_invoices_amount_6_months,
        real_invoices_amount_12_months,
        deel_invoices_amount_3_months,
        deel_invoices_amount_6_months,
        deel_invoices_amount_12_months,
        total_saas_rev_usd_lag_1,
        total_saas_rev_usd_lag_2,
        total_saas_rev_usd_lag_3,
        total_saas_rev_usd_3_months,
        total_saas_rev_usd_6_months,
        total_saas_rev_usd_12_months,
        days_since_last_contract_created,
        total_contracts,
        contracts_created_1_month,
        contracts_created_lag_2,
        contracts_created_lag_3,
        contracts_created_3_months,
        contracts_created_6_months,
        contracts_created_12_months,
        eor_contracts_created_3_months,
        eor_contracts_created_6_months,
        eor_contracts_created_12_months,
        contracts_daily_frequency,
        contracts_weekly_frequency,
        contracts_semimonthly_frequency,
        contracts_monthly_frequency,
        contracts_other_frequency,
        days_since_last_team_created,
        total_teams,
        teams_created_lag_1,
        teams_created_lag_2,
        teams_created_lag_3,
        teams_created_3_months,
        teams_created_6_months,
        teams_created_12_months,
        days_since_last_profile_created,
        total_profiles,
        total_kyc_profiles,
        total_blocked_profiles,
        profiles_created_lag_1,
        profiles_created_lag_2,
        profiles_created_lag_3,
        profiles_created_3_months,
        profiles_created_6_months,
        profiles_created_12_months,
        tickets_created_1_month,
        tickets_created_3_months,
        count_contracts_expected,
        count_contracts_new,
        count_contracts_upsell,
        count_contracts_price_up,
        count_contracts_flat,
        count_contracts_price_down,
        count_contracts_at_risk,
        count_contracts_no_payment,
        count_contracts_realized,
        count_contracts_retained,
        sum_mrr_expected,
        sum_mrr_new,
        sum_mrr_upsell,
        sum_mrr_price_up,
        sum_mrr_flat,
        sum_mrr_price_down,
        sum_mrr_at_risk,
        sum_mrr_no_payment,
        sum_mrr_retained,
        sum_mrr_realized,
        sum_mrr_diff
    from
        {{ ref('org_history') }}
),

org_risk_scoring as (
    select
        oma.organization_id,
        oma.analysed_month,
        f.has_early_invoice_processing,
        f.headquarters_country,
        f.country_risk_rating,
        f.is_admin_blocked,
        f.number_of_blocked_ic,
        f.salesforce_company_tier,
        f.has_account_onboarding_manager,
        f.has_account_owner,
        f.account_company_size,
        f.has_salesforce_account,
        f.edd1_review_status,
        coalesce(f.edd1_reject_reason is not null, false) as edd1_reject_reason_present,
        f.company_linkedin_url_provided,
        f.personal_linkedin_url_provided,
        f.company_website_url_provided,
        f.edd2_review_status,
        coalesce(f.edd2_reject_reason is not null, false) as edd2_reject_reason_present
    from
        org_monthly_analysis as oma
        join {{ ref ('fincrime_organization_risk_scoring_features_history') }} as f
            on oma.organization_id = f.organization_id
    where
        date_trunc('month', f.saved_at) = oma.analysed_month
),

churn_before as (
    select
        oma.organization_id,
        oma.analysed_month,
        max(oh.analysed_month) as last_churn_month
    from
        org_monthly_analysis as oma
        join {{ ref('org_history') }} as oh
            on oma.organization_id = oh.organization_id
    where
        oh.analysed_month < oma.analysed_month
        and oh.org_activity_type = 'churn'
    group by 1, 2
),

admin_profiles as (
    select
        oma.organization_id,
        oma.analysed_month,
        count(*) as total_admin_profiles,
        sum(case when p.created_at >= (oma.analysed_month - interval '1 month') then 1 else 0 end)
             as admin_profiles_created_lag_1,
        sum(case
            when p.created_at >= (oma.analysed_month - interval '2 months')
                and p.created_at < (oma.analysed_month - interval '1 month')
                then 1
            else 0
        end) as admin_profiles_created_lag_2,
        sum(case
                    when p.created_at >= (oma.analysed_month - interval '3 months')
                        and p.created_at < (oma.analysed_month - interval '2 months')
                        then 1
                    else 0
                end) as admin_profiles_created_lag_3,
        sum(case when p.created_at >= (oma.analysed_month - interval '3 months') then 1 else 0 end)
                     as admin_profiles_created_3_months,
        sum(case when p.created_at >= (oma.analysed_month - interval '6 months') then 1 else 0 end)
                     as admin_profiles_created_6_months,
        sum(case when p.created_at >= (oma.analysed_month - interval '12 months') then 1 else 0 end)
                     as admin_profiles_created_12_months
    from
        org_monthly_analysis as oma
        left join {{ ref('dim_organization_profiles') }} as p
            on oma.organization_id = p.organization_id
    where
        p.created_at < oma.analysed_month
        and p.role like '%ADMIN%'
     group by 1, 2
),

employee_profiles as (
    select
        oma.organization_id,
        oma.analysed_month,
        max(p.created_at) as last_employee_profile_created_at,
        count(*) as total_employee_profiles,
        sum(case when p.kyc in ('trusted', 'verified') then 1 else 0 end) as total_kyc_employee_profiles,
        sum(case when u.is_blocked = 'true' then 1 else 0 end) as total_blocked_employee_profiles,
        sum(case when p.advance_user_type != 'no advances' then 1 else 0 end) as total_advances_employee_profiles,
        sum(case when p.created_at >= (oma.analysed_month - interval '1 month') then 1 else 0 end)
            as employee_profiles_created_lag_1,
        sum(case
                when p.created_at >= (oma.analysed_month - interval '2 months')
                    and p.created_at < (oma.analysed_month - interval '1 month')
                    then 1
                else 0
            end) as employee_profiles_created_lag_2,
        sum(case
                when p.created_at >= (oma.analysed_month - interval '3 months')
                    and p.created_at < (oma.analysed_month - interval '2 months')
                    then 1
                else 0
            end) as employee_profiles_created_lag_3,
        sum(case when p.created_at >= (oma.analysed_month - interval '3 months') then 1 else 0 end)
            as employee_profiles_created_3_months,
        sum(case when p.created_at >= (oma.analysed_month - interval '6 months') then 1 else 0 end)
            as employee_profiles_created_6_months,
        sum(case when p.created_at >= (oma.analysed_month - interval '12 months') then 1 else 0 end)
            as employee_profiles_created_12_months
    from
        org_monthly_analysis as oma
        left join {{ ref('dim_team') }} as te
            on te.organization_id = oma.organization_id
        left join {{ ref('dim_team_profiles') }} as tp
            on tp.team_id = te.team_id
        left join {{ ref('dim_profile') }} as p
            on tp.profile_id = p.profile_id
        left join {{ ref('stg_deel_public__users') }} as u
            on p.user_id = u.user_id
    where
        p.created_at < oma.analysed_month
        and p.is_employee = true
    group by 1, 2
),

contract_termination_notice as (
    select
        te.organization_id,
        oma.analysed_month,
        avg(c.termination_notice_days) as avg_termination_notice_days,
        median(c.termination_notice_days) as median_termination_notice_days
    from
        org_monthly_analysis as oma
        left join {{ ref('dim_team') }} as te
            on te.organization_id = oma.organization_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on te.team_id = c.team_id
    where
        c.created_at < oma.analysed_month
    group by 1, 2
),

eor_contracts as (
    select
        te.organization_id,
        oma.analysed_month,
        max(c.created_at) as last_eor_contract_created_at,
        count(*) as total_eor_contracts
    from
        org_monthly_analysis as oma
        left join {{ ref('dim_team') }} as te
            on te.organization_id = oma.organization_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on te.team_id = c.team_id
    where
        c.created_at < oma.analysed_month
        and c.contract_type_group = 'eor'
    group by 1, 2
),

payg_contracts as (
    select
        te.organization_id,
        oma.analysed_month,
        max(c.created_at) as last_payg_contract_created_at,
        count(*) as total_payg_contracts
    from
        org_monthly_analysis as oma
        left join {{ ref('dim_team') }} as te
            on te.organization_id = oma.organization_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on te.team_id = c.team_id
    where
        c.created_at < oma.analysed_month
        and c.contract_type_group = 'payg'
    group by 1, 2
),

fixed_contracts as (
    select
        te.organization_id,
        oma.analysed_month,
        max(c.created_at) as last_fixed_contract_created_at,
        count(*) as total_fixed_contracts
    from
        org_monthly_analysis as oma
        left join {{ ref('dim_team') }} as te
            on te.organization_id = oma.organization_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on te.team_id = c.team_id
    where
        c.created_at < oma.analysed_month
        and c.contract_type_group = 'fixed'
    group by 1, 2
),

milestone_contracts as (
    select
        te.organization_id,
        oma.analysed_month,
        max(c.created_at) as last_milestone_contract_created_at,
        count(*) as total_milestone_contracts
    from
        org_monthly_analysis as oma
        left join {{ ref('dim_team') }} as te
            on te.organization_id = oma.organization_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on te.team_id = c.team_id
    where
        c.created_at < oma.analysed_month
        and c.contract_type_group = 'milestone'
    group by 1, 2
),

    completed_contracts as (
    select
        te.organization_id,
        oma.analysed_month,
        max(c.completed_at) as last_contract_completed_at,
        count(*) as total_completed_contracts,
        sum(case when c.completed_at >= (oma.analysed_month - interval '1 month') then 1 else 0 end)
            as completed_contracts_lag_1,
        sum(case
                when c.completed_at >= (oma.analysed_month - interval '2 months')
                    and c.completed_at < (oma.analysed_month - interval '1 month')
                    then 1
                else 0
            end) as completed_contracts_lag_2,
        sum(case
                when c.completed_at >= (oma.analysed_month - interval '3 months')
                    and c.completed_at < (oma.analysed_month - interval '2 months')
                    then 1
                else 0
            end) as completed_contracts_lag_3,
        sum(case when c.completed_at >= (oma.analysed_month - interval '3 months') then 1 else 0 end)
            as completed_contracts_3_months,
        sum(case when c.completed_at >= (oma.analysed_month - interval '6 months') then 1 else 0 end)
            as completed_contracts_6_months,
        sum(case when c.completed_at >= (oma.analysed_month - interval '12 months') then 1 else 0 end)
            as completed_contracts_12_months
    from
        org_monthly_analysis as oma
        left join {{ ref('dim_team') }} as te
            on te.organization_id = oma.organization_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on te.team_id = c.team_id
    where c.completed_at is not null
        and c.completed_at < oma.analysed_month
    group by 1, 2
),

paid_invoices as (
    select
        oma.organization_id,
        oma.analysed_month,
        count(*) as total_paid_invoices,
        avg(datediff('day', i.issued_at, i.paid_at)) as avg_days_to_pay_invoice,
        median(datediff('day', i.issued_at, i.paid_at)) as median_days_to_pay_invoice
    from
        org_monthly_analysis as oma
        left join {{ ref('base_invoices') }} as i
            on i.organization_id = oma.organization_id
    where
        i.is_paid = true
        and i.type = 'PAYMENT'
        and i.is_parent_invoice = false
        and i.paid_at < oma.analysed_month
    group by 1, 2
),

issued_invoices as (
    select
        i.organization_id,
        oma.analysed_month,
        count(*) as total_issued_invoices,
        min(i.due_date) as first_invoice_issued_at,
        max(i.due_date) as last_invoice_issued_at,
        sum(case when i.due_date::date >= oma.analysed_month - interval '1 month' then 1 else 0 end)
            as invoices_issued_lag_1,
        sum(case
                when i.due_date::date >= oma.analysed_month - interval '2 months'
                    and i.due_date::date < oma.analysed_month - interval '1 month'
                    then 1
            end) as invoices_issued_lag_2,
        sum(case
            when i.due_date::date >= oma.analysed_month - interval '3 months'
                and i.due_date::date < oma.analysed_month - interval '2 months'
                then 1
            end) as invoices_issued_lag_3,
        sum(case when i.due_date::date >= oma.analysed_month - interval '3 months' then 1 else 0 end)
            as invoices_issued_3_months,
        sum(case when i.due_date::date >= oma.analysed_month - interval '6 months' then 1 else 0 end)
            as invoices_issued_6_months,
        sum(case when i.due_date::date >= oma.analysed_month - interval '12 months' then 1 else 0 end)
            as invoices_issued_12_months
    from
        org_monthly_analysis as oma
        left join {{ ref('base_invoices') }} as i
            on i.organization_id = oma.organization_id
    where
        i.type = 'PAYMENT'
        and i.is_parent_invoice = false
        and i.due_date::date < oma.analysed_month
    group by 1, 2
),

overdue_invoices as (
    select
        oma.organization_id,
        oma.analysed_month,
        count(*) as total_overdue_invoices,
        min(i.due_date) as first_invoice_overdue_at,
        max(i.due_date) as last_invoice_overdue_at,
        sum(case when i.due_date::date >= oma.analysed_month - interval '1 month' then 1 else 0 end)
            as invoices_overdue_lag_1,
        sum(case
                when i.due_date::date >= oma.analysed_month - interval '2 months'
                    and i.due_date::date < oma.analysed_month - interval '1 month'
                    then 1
            end) as invoices_overdue_lag_2,
        sum(case
            when i.due_date::date >= oma.analysed_month - interval '3 months'
                and i.due_date::date < oma.analysed_month - interval '2 months'
                then 1
            end) as invoices_overdue_lag_3,
        sum(case when i.due_date::date >= oma.analysed_month - interval '3 months' then 1 else 0 end)
            as invoices_overdue_3_months,
        sum(case when i.due_date::date >= oma.analysed_month - interval '6 months' then 1 else 0 end)
            as invoices_overdue_6_months,
        sum(case when i.due_date::date >= oma.analysed_month - interval '12 months' then 1 else 0 end)
            as invoices_overdue_12_months,
        avg(datediff('day', i.due_date, i.paid_at)) as avg_days_overdue_invoice,
        avg(datediff('day', i.due_date, i.paid_at)) as median_days_overdue_invoice
    from
        org_monthly_analysis as oma
        left join {{ ref('base_invoices') }} as i
            on i.organization_id = oma.organization_id
    where
        i.paid_at::date > i.due_date::date
        and i.type = 'PAYMENT'
        and i.is_parent_invoice = false
        and i.due_date::date < oma.analysed_month
    group by 1, 2
),

not_paid_invoices as (
    select
        oma.organization_id,
        oma.analysed_month,
        count(*) as total_not_paid_invoices,
        min(i.due_date) as first_invoice_not_paid_at,
        max(i.due_date) as last_invoice_not_paid_at,
        sum(case when i.due_date::date >= oma.analysed_month - interval '1 month' then 1 else 0 end)
            as invoices_not_paid_lag_1,
        sum(case
                when i.due_date::date >= oma.analysed_month - interval '2 months'
                    and i.due_date::date < oma.analysed_month - interval '1 month'
                    then 1
            end) as invoices_not_paid_lag_2,
        sum(case
            when i.due_date::date >= oma.analysed_month - interval '3 months'
                and i.due_date::date < oma.analysed_month - interval '2 months'
                then 1
            end) as invoices_not_paid_lag_3,
        sum(case when i.due_date::date >= oma.analysed_month - interval '3 months' then 1 else 0 end)
            as invoices_not_paid_3_months,
        sum(case when i.due_date::date >= oma.analysed_month - interval '6 months' then 1 else 0 end)
            as invoices_not_paid_6_months,
        sum(case when i.due_date::date >= oma.analysed_month - interval '12 months' then 1 else 0 end)
            as invoices_not_paid_12_months
    from
        org_monthly_analysis as oma
        left join {{ ref('base_invoices') }} as i
            on i.organization_id = oma.organization_id
    where
        (datediff('day', i.due_date, i.paid_at) >= 14 or i.paid_at is null)
        and i.type = 'PAYMENT'
        and i.is_parent_invoice = false
        and i.due_date::date < oma.analysed_month
    group by 1, 2
),

advances as (
    select
        oma.organization_id,
        oma.analysed_month,
        count(*) as total_created_advances,
        sum(case when fa.created_at >= oma.analysed_month - interval '1 month' then 1 else 0 end)
            as advances_created_lag_1,
        sum(case
                when fa.created_at >= oma.analysed_month - interval '2 months'
                    and fa.created_at < oma.analysed_month - interval '1 month'
                    then 1
            end) as advances_created_lag_2,
        sum(case
            when fa.created_at >= oma.analysed_month - interval '3 months'
                and fa.created_at < oma.analysed_month - interval '2 months'
                then 1
            end) as advances_created_lag_3,
        sum(case when fa.created_at >= oma.analysed_month - interval '3 months' then 1 else 0 end)
            as advances_created_3_months,
        sum(case when fa.created_at >= oma.analysed_month - interval '6 months' then 1 else 0 end)
            as advances_created_6_months,
        sum(case when fa.created_at >= oma.analysed_month - interval '12 months' then 1 else 0 end)
            as advances_created_12_months,
        sum(case when fa.settled_at::date > fa.due_date::date then 1 else 0 end) as total_overdue_advances,
        sum(case when fa.settled_at::date > fa.due_date::date
                    and fa.due_date >= oma.analysed_month - interval '1 month' then 1 else 0 end)
            as advances_overdue_lag_1,
        sum(case
                when fa.settled_at::date > fa.due_date::date
                    and fa.due_date >= oma.analysed_month - interval '2 months'
                    and fa.due_date < oma.analysed_month - interval '1 month'
                    then 1 end)
            as advances_overdue_lag_2,
        sum(case
            when fa.settled_at::date > fa.due_date::date
                    and fa.due_date >= oma.analysed_month - interval '3 months'
                    and fa.due_date < oma.analysed_month - interval '2 months'
                    then 1 end)
            as advances_overdue_lag_3,
        sum(case when fa.settled_at::date > fa.due_date::date
                    and fa.due_date >= oma.analysed_month - interval '3 months' then 1 else 0 end)
            as advances_overdue_3_months,
        sum(case when fa.settled_at::date > fa.due_date::date
                    and fa.due_date >= oma.analysed_month - interval '6 months' then 1 else 0 end)
            as advances_overdue_6_months,
        sum(case when fa.settled_at::date > fa.due_date::date
                    and fa.due_date >= oma.analysed_month - interval '12 months' then 1 else 0 end)
            as advances_overdue_12_months,
        count(case when (datediff('day', fa.due_date, fa.settled_at) >= 14 or fa.settled_at is null) then 1 else 0 end)
            as total_not_paid_advances,
        sum(case when (datediff('day', fa.due_date, fa.settled_at) >= 14 or fa.settled_at is null)
                and fa.due_date >= oma.analysed_month - interval '1 month' then 1 else 0 end)
            as advances_not_paid_lag_1,
        sum(case
                when (datediff('day', fa.due_date, fa.settled_at) >= 14 or fa.settled_at is null)
                    and fa.due_date >= oma.analysed_month - interval '2 months'
                    and fa.due_date < oma.analysed_month - interval '1 month'
                    then 1
            end) as advances_not_paid_lag_2,
        sum(case
            when (datediff('day', fa.due_date, fa.settled_at) >= 14 or fa.settled_at is null)
                and fa.due_date >= oma.analysed_month - interval '3 months'
                and fa.due_date < oma.analysed_month - interval '2 months'
                then 1
            end) as advances_not_paid_lag_3,
        sum(case when (datediff('day', fa.due_date, fa.settled_at) >= 14 or fa.settled_at is null)
                and fa.due_date >= oma.analysed_month - interval '3 months' then 1 else 0 end)
            as advances_not_paid_3_months,
        sum(case when (datediff('day', fa.due_date, fa.settled_at) >= 14 or fa.settled_at is null)
                and fa.due_date >= oma.analysed_month - interval '6 months' then 1 else 0 end)
            as advances_not_paid_6_months,
        sum(case when (datediff('day', fa.due_date, fa.settled_at) >= 14 or fa.settled_at is null)
                and fa.due_date >= oma.analysed_month - interval '12 months' then 1 else 0 end)
            as advances_not_paid_12_months
    from
        org_monthly_analysis as oma
        left join {{ ref('dim_team') }} as te
            on te.organization_id = oma.organization_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on te.team_id = c.team_id
        left join {{ ref('fact_advances') }} as fa
            on c.contract_id = fa.contract_id
    where
        fa.created_at < oma.analysed_month
    group by 1, 2
),

target as (
    select
        oma.organization_id,
        oma.analysed_month,
        count(*) as target_due_invoices,
        sum(case when i.paid_at::date > i.due_date::date then 1 else 0 end) as target_overdue_invoices,
        sum(case when datediff('day', i.due_date, i.paid_at) >= 14 or i.paid_at is null then 1 else 0 end)
            as target_not_paid_invoices
    from
        org_monthly_analysis as oma
        left join {{ ref('base_invoices') }} as i
            on i.organization_id = oma.organization_id
    where
        i.type = 'PAYMENT'
        and i.is_parent_invoice = false
        and date_trunc('month', i.due_date) = oma.analysed_month
    group by 1, 2
)

select
    oma.*,
    ors.has_early_invoice_processing,
    ors.headquarters_country,
    ors.country_risk_rating,
    ors.is_admin_blocked,
    ors.number_of_blocked_ic,
    ors.salesforce_company_tier,
    ors.has_account_onboarding_manager,
    ors.has_account_owner,
    ors.account_company_size,
    ors.has_salesforce_account,
    ors.edd1_review_status,
    ors.edd1_reject_reason_present,
    ors.company_linkedin_url_provided,
    ors.personal_linkedin_url_provided,
    ors.company_website_url_provided,
    ors.edd2_review_status,
    ors.edd2_reject_reason_present,
    coalesce(cb.organization_id is not null, false) as churn_before,
    coalesce(months_between(oma.analysed_month, cb.last_churn_month), 0) as churn_months_ago,
    coalesce(ap.total_admin_profiles, 0) as total_admin_profiles,
    coalesce(ap.admin_profiles_created_lag_1, 0) as admin_profiles_created_lag_1,
    coalesce(ap.admin_profiles_created_lag_2, 0) as admin_profiles_created_lag_2,
    coalesce(ap.admin_profiles_created_lag_3, 0) as admin_profiles_created_lag_3,
    coalesce(ap.admin_profiles_created_3_months, 0) as admin_profiles_created_3_months,
    coalesce(ap.admin_profiles_created_6_months, 0) as admin_profiles_created_6_months,
    coalesce(ap.admin_profiles_created_12_months, 0) as admin_profiles_created_12_months,
    coalesce(datediff('day', ep.last_employee_profile_created_at, oma.analysed_month), 0)
                                                     as days_since_last_employee_profile_created,
    coalesce(ep.total_employee_profiles, 0) as total_employee_profiles,
    coalesce(ep.total_kyc_employee_profiles, 0) as total_kyc_employee_profiles,
    coalesce(ep.total_blocked_employee_profiles, 0) as total_blocked_employee_profiles,
    coalesce(ep.total_advances_employee_profiles, 0) as total_advances_employee_profiles,
    coalesce(ep.employee_profiles_created_lag_1, 0) as employee_profiles_created_lag_1,
    coalesce(ep.employee_profiles_created_lag_2, 0) as employee_profiles_created_lag_2,
    coalesce(ep.employee_profiles_created_lag_3, 0) as employee_profiles_created_lag_3,
    coalesce(ep.employee_profiles_created_3_months, 0) as employee_profiles_created_3_months,
    coalesce(ep.employee_profiles_created_6_months, 0) as employee_profiles_created_6_months,
    coalesce(ep.employee_profiles_created_12_months, 0) as employee_profiles_created_12_months,
    coalesce(datediff('day', ec.last_eor_contract_created_at, oma.analysed_month), 0)
                                                      as days_since_last_eor_contract_created,
    coalesce(datediff('day', pc.last_payg_contract_created_at, oma.analysed_month), 0)
                                                      as days_since_last_payg_contract_created,
    coalesce(datediff('day', fc.last_fixed_contract_created_at, oma.analysed_month), 0)
                                                      as days_since_last_fixed_contract_created,
    coalesce(datediff('day', mc.last_milestone_contract_created_at, oma.analysed_month), 0)
                                                      as days_since_last_milestone_contract_created,
    coalesce(ec.total_eor_contracts, 0) as total_eor_contracts,
    coalesce(pc.total_payg_contracts, 0) as total_payg_contracts,
    coalesce(fc.total_fixed_contracts, 0) as total_fixed_contracts,
    coalesce(mc.total_milestone_contracts, 0) as total_milestone_contracts,
    coalesce(ctn.avg_termination_notice_days, 0) as avg_termination_notice_days,
    coalesce(ctn.median_termination_notice_days, 0) as median_termination_notice_days,
    coalesce(cc.total_completed_contracts, 0) as total_completed_contracts,
    coalesce(datediff('day', cc.last_contract_completed_at, oma.analysed_month), 0)
                                                      as days_since_last_contract_completed_at,
    coalesce(cc.completed_contracts_lag_1, 0) as completed_contracts_lag_1,
    coalesce(cc.completed_contracts_lag_2, 0) as completed_contracts_lag_2,
    coalesce(cc.completed_contracts_lag_3, 0) as completed_contracts_lag_3,
    coalesce(cc.completed_contracts_3_months, 0) as completed_contracts_3_months,
    coalesce(cc.completed_contracts_6_months, 0) as completed_contracts_6_months,
    coalesce(cc.completed_contracts_12_months, 0) as completed_contracts_12_months,
    coalesce(ii.total_issued_invoices, 0) as total_issued_invoices,
    coalesce(datediff('day', ii.first_invoice_issued_at, oma.analysed_month), 0)
                                                       as days_since_first_invoice_issued,
    coalesce(datediff('day', ii.last_invoice_issued_at, oma.analysed_month), 0)
                                                       as days_since_last_invoice_issued,
    coalesce(ii.invoices_issued_lag_1, 0) as ivoices_issued_lag_1,
    coalesce(ii.invoices_issued_lag_2, 0) as ivoices_issued_lag_2,
    coalesce(ii.invoices_issued_lag_3, 0) as ivoices_issued_lag_3,
    coalesce(ii.invoices_issued_3_months, 0) as ivoices_issued_3_months,
    coalesce(ii.invoices_issued_6_months, 0) as ivoices_issued_6_months,
    coalesce(ii.invoices_issued_12_months, 0) as ivoices_issued_12_months,
    coalesce(pi.avg_days_to_pay_invoice, 0) as avg_days_to_pay_invoice,
    coalesce(pi.median_days_to_pay_invoice, 0) as median_days_to_pay_invoice,
    coalesce(oi.total_overdue_invoices, 0) as total_overdue_invoices,
    coalesce(datediff('day', oi.first_invoice_overdue_at, oma.analysed_month), 0)
                                                       as days_since_first_invoice_overdue,
    coalesce(datediff('day', oi.last_invoice_overdue_at, oma.analysed_month), 0)
                                                       as days_since_last_invoice_overdue,
    coalesce(oi.invoices_overdue_lag_1, 0) as ivoices_overdue_lag_1,
    coalesce(oi.invoices_overdue_lag_2, 0) as ivoices_overdue_lag_2,
    coalesce(oi.invoices_overdue_lag_3, 0) as ivoices_overdue_lag_3,
    coalesce(oi.invoices_overdue_3_months, 0) as ivoices_overdue_3_months,
    coalesce(oi.invoices_overdue_6_months, 0) as ivoices_overdue_6_months,
    coalesce(oi.invoices_overdue_12_months, 0) as ivoices_overdue_12_months,
    coalesce(oi.total_overdue_invoices / ii.total_issued_invoices, 0) as total_overdue_invoices_share,
    coalesce(oi.invoices_overdue_lag_1 / ii.total_issued_invoices, 0) as ivoices_overdue_lag_1_share,
    coalesce(oi.invoices_overdue_lag_2 / ii.total_issued_invoices, 0) as ivoices_overdue_lag_2_share,
    coalesce(oi.invoices_overdue_lag_3 / ii.total_issued_invoices, 0) as ivoices_overdue_lag_3_share,
    coalesce(oi.invoices_overdue_3_months / ii.total_issued_invoices, 0) as ivoices_overdue_3_months_share,
    coalesce(oi.invoices_overdue_6_months / ii.total_issued_invoices, 0) as ivoices_overdue_6_months_share,
    coalesce(oi.invoices_overdue_12_months / ii.total_issued_invoices, 0) as ivoices_overdue_12_months_share,
    coalesce(oi.avg_days_overdue_invoice, 0) as avg_days_overdue_invoice,
    coalesce(oi.median_days_overdue_invoice, 0) as median_days_overdue_invoice,
    coalesce(npi.total_not_paid_invoices, 0) as total_not_paid_invoices,
    coalesce(datediff('day', npi.first_invoice_not_paid_at, oma.analysed_month), 0)
                                                        as days_since_first_invoice_not_paid,
    coalesce(datediff('day', npi.last_invoice_not_paid_at, oma.analysed_month), 0)
                                                        as days_since_last_invoice_not_paid,
    coalesce(npi.invoices_not_paid_lag_1, 0) as ivoices_not_paid_lag_1,
    coalesce(npi.invoices_not_paid_lag_2, 0) as ivoices_not_paid_lag_2,
    coalesce(npi.invoices_not_paid_lag_3, 0) as ivoices_not_paid_lag_3,
    coalesce(npi.invoices_not_paid_3_months, 0) as ivoices_not_paid_3_months,
    coalesce(npi.invoices_not_paid_6_months, 0) as ivoices_not_paid_6_months,
    coalesce(npi.invoices_not_paid_12_months, 0) as ivoices_not_paid_12_months,
    coalesce(npi.total_not_paid_invoices / ii.total_issued_invoices, 0) as total_not_paid_invoices_share,
    coalesce(npi.invoices_not_paid_lag_1 / ii.total_issued_invoices, 0) as ivoices_not_paid_lag_1_share,
    coalesce(npi.invoices_not_paid_lag_2 / ii.total_issued_invoices, 0) as ivoices_not_paid_lag_2_share,
    coalesce(npi.invoices_not_paid_lag_3 / ii.total_issued_invoices, 0) as ivoices_not_paid_lag_3_share,
    coalesce(npi.invoices_not_paid_3_months / ii.total_issued_invoices, 0) as ivoices_not_paid_3_months_share,
    coalesce(npi.invoices_not_paid_6_months / ii.total_issued_invoices, 0) as ivoices_not_paid_6_months_share,
    coalesce(npi.invoices_not_paid_12_months / ii.total_issued_invoices, 0) as ivoices_not_paid_12_months_share,
    coalesce(a.total_created_advances, 0) as total_created_advances,
    coalesce(a.advances_created_lag_1, 0) as advances_created_lag_1,
    coalesce(a.advances_created_lag_2, 0) as advances_created_lag_2,
    coalesce(a.advances_created_lag_3, 0) as advances_created_lag_3,
    coalesce(a.advances_created_3_months, 0) as advances_created_3_months,
    coalesce(a.advances_created_6_months, 0) as advances_created_6_months,
    coalesce(a.advances_created_12_months, 0) as advances_created_12_months,
    coalesce(a.total_overdue_advances, 0) as total_overdue_advances,
    coalesce(a.advances_overdue_lag_1, 0) as advances_overdue_lag_1,
    coalesce(a.advances_overdue_lag_2, 0) as advances_overdue_lag_2,
    coalesce(a.advances_overdue_lag_3, 0) as advances_overdue_lag_3,
    coalesce(a.advances_overdue_3_months, 0) as advances_overdue_3_months,
    coalesce(a.advances_overdue_6_months, 0) as advances_overdue_6_months,
    coalesce(a.advances_overdue_12_months, 0) as advances_overdue_12_months,
    coalesce(a.total_not_paid_advances, 0) as total_not_paid_advances,
    coalesce(a.advances_not_paid_lag_1, 0) as advances_not_paid_lag_1,
    coalesce(a.advances_not_paid_lag_2, 0) as advances_not_paid_lag_2,
    coalesce(a.advances_not_paid_lag_3, 0) as advances_not_paid_lag_3,
    coalesce(a.advances_not_paid_3_months, 0) as advances_not_paid_3_months,
    coalesce(a.advances_not_paid_6_months, 0) as advances_not_paid_6_months,
    coalesce(a.advances_not_paid_12_months, 0) as advances_not_paid_12_months,
    coalesce(t.target_due_invoices, 0) as target_due_invoices,
    coalesce(t.target_overdue_invoices, 0) as target_overdue_invoices,
    coalesce(t.target_not_paid_invoices, 0) as target_not_paid_invoices,
    coalesce(t.target_overdue_invoices / t.target_due_invoices, 0) as target_overdue_invoices_share,
    coalesce(t.target_not_paid_invoices / t.target_due_invoices, 0) as target_not_paid_invoices_share,
    current_timestamp(2) as saved_at
from
    org_monthly_analysis oma
left join org_risk_scoring as ors
    on oma.organization_id = ors.organization_id
    and oma.analysed_month = ors.analysed_month
left join churn_before cb
    on oma.organization_id = cb.organization_id
    and oma.analysed_month = cb.analysed_month
left join admin_profiles as ap
    on oma.organization_id = ap.organization_id
    and oma.analysed_month = ap.analysed_month
left join employee_profiles as ep
    on oma.organization_id = ep.organization_id
    and oma.analysed_month = ep.analysed_month
left join contract_termination_notice as ctn
    on oma.organization_id = ctn.organization_id
    and oma.analysed_month = ctn.analysed_month
left join eor_contracts as ec
    on oma.organization_id = ec.organization_id
    and oma.analysed_month = ec.analysed_month
left join payg_contracts as pc
    on oma.organization_id = pc.organization_id
    and oma.analysed_month = pc.analysed_month
left join fixed_contracts as fc
    on oma.organization_id = fc.organization_id
    and oma.analysed_month = fc.analysed_month
left join milestone_contracts as mc
    on oma.organization_id = mc.organization_id
    and oma.analysed_month = mc.analysed_month
left join completed_contracts as cc
    on oma.organization_id = cc.organization_id
    and oma.analysed_month = cc.analysed_month
left join paid_invoices as pi
    on oma.organization_id = pi.organization_id
    and oma.analysed_month = pi.analysed_month
left join issued_invoices as ii
    on oma.organization_id = ii.organization_id
    and oma.analysed_month = ii.analysed_month
left join overdue_invoices as oi
    on oma.organization_id = oi.organization_id
    and oma.analysed_month = oi.analysed_month
left join not_paid_invoices as npi
    on oma.organization_id = npi.organization_id
    and oma.analysed_month = npi.analysed_month
left join advances as a
    on oma.organization_id = a.organization_id
    and oma.analysed_month = a.analysed_month
left join target as t
    on oma.organization_id = t.organization_id
    and oma.analysed_month = t.analysed_month
