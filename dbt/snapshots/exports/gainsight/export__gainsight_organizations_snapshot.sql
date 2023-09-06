{% snapshot export__gainsight_organizations_snapshot %}

{{ config(
    tags = ['daily'],
    target_schema = 'export_gainsight',
    unique_key = 'organization_id',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true
  )
}}

with organizations as (
    select
        organization_id,
        account_id as sf_account_id,
        'https://admin.deel.network/organizations/' || organization_id || '/overview' as admin_link,
        name as organization_name,
        domain,
        financial_poc_full_name,
        financial_poc_email,
        org_age_in_months,
        netx_days_until_payment_due,
        has_early_invoice_processing,
        is_churn,
        first_payment_date,
        last_payment_date,
        last_saas_revenue_date,
        created_date
    from {{ ref('dim_organization') }}
),

clients_stats as (
    select
        fc.organization_id,
        count(distinct aca.contract_id) as count_total_contracts_active,
        count(distinct case when aca.contract_type_group = 'milestone' then aca.contract_oid end) as count_milestone_contracts_active,
        count(distinct case when aca.contract_type_group = 'fixed' then aca.contract_oid end) as count_fixed_contracts_active,
        count(distinct case when aca.contract_type_group = 'payg' then aca.contract_oid end) as count_payg_contracts_active,
        count(distinct case when aca.contract_type_main = 'eor' then aca.contract_oid end) as count_eor_contracts_active,
        count(distinct case when aca.contract_type_main = 'ic' and fc.is_shielded then aca.contract_oid end) as count_shielded_contracts_active
    from
        {{ ref('all_contracts_activity') }} aca
        inner join {{ ref('fact_contracts') }} fc
            on aca.contract_oid = fc.contract_oid
    where
        to_char(aca.date, 'YYYY-MM') = to_char(current_timestamp(), 'YYYY-MM')
        and aca.is_month_last_day_or_now = 1
    group by 1
),

current_revenue_stats as ( -- pull in latest month for running total revenues
    select *
    from {{ ref('organization_revenues_monthly') }}
    where is_latest_month = true
),

previous_month_revenue_comparison as ( -- pull in previous month for comparison revenue values
    select *
    from {{ ref('organization_revenues_monthly') }}
    where month_date = date_trunc(month, current_date) - interval '1 Month'
),

previous_3_month_revenue_comparison as ( -- pull in previous 3 month for comparison revenue values
    select
        month_date,
        organization_id,
        saas_revenue_in_usd as saas_revenue_previous_3months
    from {{ ref('organization_revenues_monthly') }}
    where month_date = date_trunc(month, current_date) - interval '3 Month'
),

previous_6_month_revenue_comparison as ( -- pull in previous 6 month for comparison revenue values
    select
        month_date,
        organization_id,
        saas_revenue_in_usd as saas_revenue_previous_6months
    from {{ ref('organization_revenues_monthly') }}
    where month_date = date_trunc(month, current_date) - interval '6 Month'
),

rolling_eor_terminations as (
    select
        c.organization_id,
        count(distinct c.contract_id) as count_eor_terminations_requested_last30d
    from
        {{ ref('fact_eor_contracts') }} as ec
        left join {{ ref('fact_contracts') }} as c
            on c.contract_id = ec.contract_id
        inner join {{ ref('eor_termination_flows') }} as etf
            on etf.eor_contract_id = ec.eor_contract_id
            and etf.status != 'CANCELLED'
            and etf.cancelled_at is null
    where etf.created_at::date >= current_date - interval '30 days'
    group by 1
),

rolling_ic_terminations as (
    select
        c.organization_id,
        count(distinct iff(c.is_shielded = false, c.contract_id, null)) as count_ic_terminations_requested_last30d,
        count(distinct iff(c.is_shielded = true, c.contract_id, null)) as count_shield_terminations_requested_last30d
    from {{ ref('fact_contracts') }} as c
        inner join {{ ref('int_contract_terminations') }} as ct
            on c.contract_id = ct.contract_id
    where ct.created_at >= current_date - interval '30 days'
    group by 1
),

last_6_month_active_contracts as ( -- cte for grabbing the total number of active contracts created in the past 6 completed months
    select
        organization_id,
        count(distinct contract_oid) as count_total_six_month_created_contracts_active
    from {{ ref('fact_contracts') }}
    where
        is_active_now = true
        and created_at between date_trunc(month, current_date) - interval '6 Month' and date_trunc(month, current_date) - interval '1 day'
        and effective_date between date_trunc(month, current_date) - interval '6 Month' and date_trunc(month, current_date) - interval '1 day'
    group by 1
),

current_payg_no_work_submitted as (
    select
        organization_id,
        count(distinct contract_id) as count_payg_contracts_no_work
    from {{ ref('fact_contracts') }}
    where
        has_work_submitted_payg = false
        and is_active_now = true
    group by 1
),

org_ic_discount_end_dates as ( -- latest IC discount end date per org
    select
        organization_id,
        max(trial_end_at)::date as discount_ic_end_date
    from {{ ref('fact_saas_fees') }}
    where type = 'per_contract'
    group by 1
),

invoice_report_organization as (
    select *
    from {{ ref('invoice_report_organization') }}
),

integrations_first_active as ( -- minimum activated_at for any integration per org
    select
        organization_id,
        min(activated_at)::date as first_integration_date
    from {{ ref('fact_integrations') }}
    group by 1
),

last_churn_month as (
    select
        organization_id,
        max(analysed_month) as last_churn_month
    from {{ ref('churn_and_retention') }}
    where
        analysed_month < date_trunc(month, current_date())
        and organization_activity_type = 'churn'
    group by 1
),

organization_onboarding as (
    select
        organization_id,
        onboarding_completed_datetime as onboarding_check_list_completed_at
    from {{ ref('fact_signup_and_onboarding_organizations') }}
),

org_churn_prediction as (
    select
        organization_id,
        churn_predicted_probability,
        analysed_month,
        churn_predicted_at
    from {{ ref('stg_machine_learning_deel__org_churn_prediction') }}
    where analysed_month = date_trunc(month, current_date()) - interval '1 month'
),

ticket_sentiment_indicator as (
    select
        organization_id,
        avg(ticket_sentiment) as average_ticket_sentiment
    from {{ ref('int_zd_sentiment') }}
    where created_at >= current_date() - interval '3 months'
    group by organization_id
),

final as (
    select

    -- IDs
        o.organization_id,
        o.sf_account_id,

    -- Strings
        o.admin_link,
        o.organization_name,
        o.domain,
        o.financial_poc_full_name,
        o.financial_poc_email,
        case
            when o.is_churn = true then 'Churned'
            when o.is_churn = false then 'Not churned'
        end as churn_status,

    -- Numbers
        -- Misc
        o.org_age_in_months,
        ocp.churn_predicted_probability,
        tsi.average_ticket_sentiment,
        o.netx_days_until_payment_due,
        -- Contracts
        cs.count_total_contracts_active,
        cs.count_eor_contracts_active,
        cs.count_milestone_contracts_active,
        cs.count_fixed_contracts_active,
        cs.count_payg_contracts_active,
        cs.count_shielded_contracts_active,
        coalesce(ret.count_eor_terminations_requested_last30d, 0) as count_eor_terminations_requested_last30d,
        coalesce(rit.count_ic_terminations_requested_last30d, 0) as count_ic_terminations_requested_last30d,
        coalesce(rit.count_shield_terminations_requested_last30d, 0) as count_shield_terminations_requested_last30d,
        ifnull(count_eor_terminations_requested_last30d, 0) + ifnull(count_ic_terminations_requested_last30d, 0) + ifnull(count_shield_terminations_requested_last30d, 0) as count_total_terminations_requested_last30d,
        lsmac.count_total_six_month_created_contracts_active,
        nws.count_payg_contracts_no_work,
        -- Revenues
        round(pmrc.revenue_in_usd, 2) as last_month_revenue,
        round(pmrc.saas_revenue_in_usd, 2) as last_month_saas_revenue,
        round(pmrc.saas_revenue_in_usd - pmrc3.saas_revenue_previous_3months,2) as latest_saas_revenue_3month_diff,
        round((pmrc.saas_revenue_in_usd - pmrc3.saas_revenue_previous_3months) / nullif(pmrc3.saas_revenue_previous_3months, 0),2) as latest_saas_revenue_3month_change,
        round(pmrc.saas_revenue_in_usd - pmrc6.saas_revenue_previous_6months,2) as latest_saas_revenue_6month_diff,
        round((pmrc.saas_revenue_in_usd - pmrc6.saas_revenue_previous_6months) / nullif(pmrc6.saas_revenue_previous_6months, 0),2) as latest_saas_revenue_6month_change,
        round(pmrc.non_saas_revenue_in_usd, 2) as last_month_non_saas_revenue,
        round(cmrs.total_revenue_in_usd, 2) as total_revenue,
        round(cmrs.total_eor_revenue_in_usd, 2) as total_eor_revenue,
        round(cmrs.total_contractor_revenue_in_usd, 2) as total_contractor_revenue,
        round(cmrs.total_saas_revenue_in_usd, 2) as total_saas_revenue,
        round(cmrs.total_shield_revenue_in_usd, 2) as total_shield_revenue,
        round(cmrs.total_other_revenue_in_usd, 2) as total_other_revenue,
        coalesce(round(pmrc.mrr_in_usd, 2), 0) as mrr,
        coalesce(round(pmrc.eor_mrr_in_usd, 2), 0) as eor_mrr,
        coalesce(round(pmrc.fixed_mrr_in_usd + pmrc.milestone_mrr_in_usd + pmrc.payg_mrr_in_usd, 2), 0) as contractor_mrr,
        coalesce(round(pmrc.shield_mrr_in_usd, 2), 0) as shield_mrr,
        coalesce(round(pmrc.other_mrr_in_usd, 2), 0) as other_mrr,
        round(pmrc.arr_in_usd, 2) as total_arr,
        round(pmrc.saas_arr_in_usd, 2) as total_saas_arr,
        round(pmrc.non_saas_arr_in_usd, 2) as total_non_saas_arr,
        pmrc.latest_saas_revenue_change as latest_saas_change,
        pmrc.latest_revenue_change as latest_total_rev_change,
        -- Invoices
        datediff(day, iro.min_eor_overdue_start::date, current_date) as count_days_eor_outstanding,
        iro.count_eor_overdue_invoices as count_eor_outstanding_invoices,
        iro.usd_amount_eor_overdue_invoices as total_invoice_amount_usd_eor_outstanding_invoices,
        datediff(day, iro.min_overdue_start::date, current_date) as count_days_outstanding,
        iro.count_overdue_invoices as count_outstanding_invoices,
        iro.usd_amount_overdue_invoices as total_invoice_amount_usd_outstanding_invoices,
        datediff(day, iro.min_pending_start::date, current_date) as count_days_pending,
        iro.count_pending_invoices,
        iro.usd_amount_pending_invoices,
        datediff(day, iro.min_processing_start::date, current_date) as count_days_processing,
        iro.count_processing_invoices,
        iro.usd_amount_processing_invoices,

    -- Booleans
        o.has_early_invoice_processing,

    -- Dates
        o.first_payment_date,
        o.last_payment_date,
        o.last_saas_revenue_date,
        o.created_date,
        oid.discount_ic_end_date,
        ia.first_integration_date,
        lcm.last_churn_month,

    -- Timestamps
        iro.min_eor_overdue_start as min_eor_outstanding_start,
        iro.min_overdue_start as min_outstanding_start,
        iro.min_pending_start,
        iro.min_processing_start,
        oo.onboarding_check_list_completed_at,
        ocp.churn_predicted_at

    from
        organizations as o
        left join clients_stats as cs
            on cs.organization_id = o.organization_id
        left join org_churn_prediction as ocp
            on ocp.organization_id = o.organization_id
        left join ticket_sentiment_indicator as tsi
            on tsi.organization_id = o.organization_id
        left join current_revenue_stats as cmrs
            on cmrs.organization_id = o.organization_id
        left join previous_month_revenue_comparison as pmrc
            on pmrc.organization_id = o.organization_id
        left join previous_3_month_revenue_comparison as pmrc3
            on pmrc3.organization_id = o.organization_id
        left join previous_6_month_revenue_comparison as pmrc6
            on pmrc6.organization_id = o.organization_id
        left join rolling_eor_terminations as ret
            on ret.organization_id = o.organization_id
        left join rolling_ic_terminations as rit
            on rit.organization_id = o.organization_id
        left join last_6_month_active_contracts as lsmac
            on lsmac.organization_id = o.organization_id
        left join org_ic_discount_end_dates as oid
            on oid.organization_id = o.organization_id
        left join organization_onboarding as oo
            on oo.organization_id = o.organization_id
        left join last_churn_month as lcm
            on lcm.organization_id = o.organization_id
        left join integrations_first_active as ia
            on ia.organization_id = o.organization_id
        left join current_payg_no_work_submitted as nws
            on nws.organization_id = o.organization_id
        left join invoice_report_organization as iro
            on iro.organization_id = o.organization_id
)

select *
from final

{% endsnapshot %}
