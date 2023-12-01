{% snapshot export__gainsight_organizations_snapshot %}

{{ config(
    tags = ['gainsight'],
    target_schema = 'export_gainsight',
    unique_key = 'organization_id',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true
  )
}}

--------- Import the core organization object ---------
    with organizations as (
        select
            organization_id,
            account_id as sf_account_id,
            'https://admin.deel.network/organizations/' || organization_id || '/overview' as admin_link,
            iff(lower(name) = 'null', 'Customer did not name organization', name) as organization_name,
            domain,
            financial_poc_full_name,
            financial_poc_email,
            case
                when is_churn = true then 'Churned'
                when is_churn = false then 'Not churned'
            end as churn_status,
            engage_billing_status,
            org_age_in_months,
            average_ticket_sentiment,
            churn_predicted_probability,
            netx_days_until_payment_due as count_netx_days_until_payment_due,
            has_insights_enabled,
            is_deel_hr_enabled,
            is_global_payroll_enabled,
            is_deel_peo_enabled,
            is_deel_shield_enabled,
            latest_revenue_saas_change,
            latest_revenue_saas_diff,
            latest_revenue_change,
            last_month_revenue,
            last_month_revenue_saas,
            last_month_revenue_non_saas,
            total_revenue,
            total_revenue_eor,
            total_revenue_contractor,
            total_revenue_saas,
            total_revenue_shield,
            total_revenue_other,
            sum_mrr,
            sum_eor_mrr,
            sum_milestone_mrr,
            sum_fixed_mrr,
            sum_payg_mrr,
            sum_shield_mrr,
            sum_other_mrr,
            total_arr,
            total_arr_saas,
            total_arr_non_saas,
            count_total_contracts_active,
            count_eor_contracts_active,
            count_milestone_contracts_active,
            count_fixed_contracts_active,
            count_payg_contracts_active,
            count_shielded_contracts_active,
            count_gp_contracts_active,
            count_peo_contracts_active,
            count_hris_contracts_active,
            count_total_contracts_active_w_premium,
            count_countries_five_eor,
            count_countries_three_eor,
            has_early_invoice_processing,
            first_payment_date as min_payment_date,
            last_payment_date as max_payment_date,
            last_saas_revenue_date as max_saas_revenue_date,
            min_integration_date,
            max_churn_month,
            max_discount_ic_end_at,
            churn_predicted_at,
            created_date
        from {{ ref('dim_organization') }}
    ),

    --------- Import onboarding activity metrics ---------
    -- Todo: need to move this to dim_org
    organization_onboarding as (
        select
            organization_id,
            onboarding_completed_datetime as onboarding_check_list_completed_at
        from {{ ref('fact_signup_and_onboarding_organizations') }}
    ),

    --------- Import revenue monthly aggregations ---------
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

    --------- Import CS specific invoice reporting records ---------
    invoice_report_organization as (
        select *
        from {{ ref('int_invoice_report_organization') }}
    ),

    --------- Import contract core model ---------
    -- Todo: All of this logic should be moved to fact_contracts  - or have it added to an activity model
    --  -- possibly a column for is_terminated and a timestamp for creation
    --  -- a field for is_created_last6m

    -- Todo: should this move to dim_org?

    rolling_eor_terminations as (
        select
            c.organization_id,
            count(distinct c.contract_id) as count_terminations_eor_requested_last30d
        from
            {{ ref('fact_eor_contracts') }} as ec
            left join {{ ref('fact_contracts') }} as c
                on ec.contract_id = c.contract_id
            inner join {{ ref('eor_termination_flows') }} as etf
                on
                    ec.eor_contract_id = etf.eor_contract_id
                    and etf.status != 'CANCELLED'
                    and etf.cancelled_at is null
        where etf.created_at::date >= current_date - interval '30 days'
        group by 1
    ),

    rolling_ic_terminations as (
        select
            c.organization_id,
            count(distinct iff(c.is_shielded = false, c.contract_id, null)) as count_terminations_ic_requested_last30d,
            count(distinct iff(c.is_shielded = true, c.contract_id, null)) as count_terminations_shield_requested_last30d
        from {{ ref('fact_contracts') }} as c
            inner join {{ ref('int_contract_terminations') }} as ct
                on c.contract_id = ct.contract_id
        where ct.created_at >= current_date - interval '30 days'
        group by 1
    ),

    last_6_month_active_contracts as ( -- cte for grabbing the total number of active contracts created in the past 6 completed months
        select
            organization_id,
            count(distinct contract_oid) as count_contracts_active_created_last6m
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
            count(distinct contract_id) as count_contracts_payg_no_work
        from {{ ref('fact_contracts') }}
        where
            has_work_submitted_payg = false
            and is_active_now = true
        group by 1
    ),

    -----------------------
    -----------------------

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
            o.churn_status,
            o.engage_billing_status,

            -- Numbers
            -- Misc
            o.org_age_in_months,
            o.churn_predicted_probability,
            o.average_ticket_sentiment,
            o.count_netx_days_until_payment_due,
            -- Contracts
            o.count_total_contracts_active as count_contracts_active_total,
            o.count_eor_contracts_active as count_contracts_active_eor,
            o.count_milestone_contracts_active as count_contracts_active_milestone,
            o.count_fixed_contracts_active as count_contracts_active_fixed,
            o.count_payg_contracts_active as count_contracts_active_payg,
            o.count_shielded_contracts_active as count_contracts_active_shield,
            o.count_gp_contracts_active as count_contracts_active_gp,
            o.count_peo_contracts_active as count_contracts_active_peo,
            o.count_hris_contracts_active as count_contracts_active_hris,
            o.count_total_contracts_active_w_premium as count_total_contracts_active_w_premium,
            coalesce(ret.count_terminations_eor_requested_last30d, 0) as count_terminations_eor_requested_last30d,
            coalesce(rit.count_terminations_ic_requested_last30d, 0) as count_terminations_ic_requested_last30d,
            coalesce(rit.count_terminations_shield_requested_last30d, 0) as count_terminations_shield_requested_last30d,
            coalesce(count_terminations_eor_requested_last30d, 0)
            + coalesce(count_terminations_ic_requested_last30d, 0)
            + coalesce(count_terminations_shield_requested_last30d, 0) as count_terminations_total_requested_last30d,
            lsmac.count_contracts_active_created_last6m,
            nws.count_contracts_payg_no_work,
            o.count_countries_five_eor,
            o.count_countries_three_eor,
            -- Revenues
            o.latest_revenue_saas_change,
            o.latest_revenue_change,
            round(o.latest_revenue_saas_diff, 2) as latest_revenue_saas_diff,
            round(o.last_month_revenue, 2) as last_month_revenue,
            round(o.last_month_revenue_saas, 2) as last_month_revenue_saas,
            round(o.last_month_revenue_non_saas, 2) as last_month_revenue_non_saas,
            round(o.last_month_revenue_saas - pmrc3.saas_revenue_previous_3months, 2) as latest_revenue_saas_3m_diff,
            round((o.last_month_revenue_saas - pmrc3.saas_revenue_previous_3months) / nullif(pmrc3.saas_revenue_previous_3months, 0), 2)
                as latest_revenue_saas_3m_change,
            round(o.last_month_revenue_saas - pmrc6.saas_revenue_previous_6months, 2) as latest_revenue_saas_6m_diff,
            round((o.last_month_revenue_saas - pmrc6.saas_revenue_previous_6months) / nullif(pmrc6.saas_revenue_previous_6months, 0), 2)
                as latest_revenue_saas_6m_change,
            round(o.total_revenue, 2) as total_revenue,
            round(o.total_revenue_eor, 2) as total_revenue_eor,
            round(o.total_revenue_contractor, 2) as total_revenue_contractor,
            round(o.total_revenue_saas, 2) as total_revenue_saas,
            round(o.total_revenue_shield, 2) as total_revenue_shield,
            round(o.total_revenue_other, 2) as total_revenue_other,
            coalesce(round(o.sum_mrr, 2), 0) as mrr,
            coalesce(round(o.sum_eor_mrr, 2), 0) as mrr_eor,
            coalesce(round(
                coalesce(o.sum_fixed_mrr, 0)
                + coalesce(o.sum_milestone_mrr, 0)
                + coalesce(o.sum_payg_mrr, 0), 2
            ), 0) as mrr_contractor,
            coalesce(round(o.sum_shield_mrr, 2), 0) as mrr_shield,
            coalesce(round(o.sum_other_mrr, 2), 0) as mrr_other,
            round(o.total_arr, 2) as total_arr,
            round(o.total_arr_saas, 2) as total_arr_saas,
            round(o.total_arr_non_saas, 2) as total_arr_non_saas,
            -- Invoices
            datediff(day, iro.min_eor_overdue_start::date, current_date) as count_days_eor_outstanding,
            iro.count_eor_overdue_invoices as count_invoices_eor_outstanding,
            iro.usd_amount_eor_overdue_invoices as total_amount_usd_invoices_eor_outstanding,
            datediff(day, iro.min_overdue_start::date, current_date) as count_days_outstanding,
            iro.count_overdue_invoices as count_invoices_outstanding,
            iro.usd_amount_overdue_invoices as total_amount_usd_invoices_outstanding,
            datediff(day, iro.min_pending_start::date, current_date) as count_days_pending,
            iro.count_pending_invoices as count_invoices_pending,
            iro.usd_amount_pending_invoices as total_amount_usd_invoices_pending,
            datediff(day, iro.min_processing_start::date, current_date) as count_days_processing,
            iro.count_processing_invoices as count_invoices_processing,
            iro.usd_amount_processing_invoices as total_amount_usd_invoices_processing,

            -- Booleans
            o.has_early_invoice_processing,
            o.has_insights_enabled,
            o.is_deel_hr_enabled,
            o.is_global_payroll_enabled,
            o.is_deel_peo_enabled,
            o.is_deel_shield_enabled,

            -- Dates
            o.min_payment_date,
            o.max_payment_date,
            o.max_saas_revenue_date,
            o.created_date,
            o.max_discount_ic_end_at,
            o.min_integration_date,
            o.max_churn_month,

            -- Timestamps
            iro.min_eor_overdue_start as min_invoice_eor_outstanding_at,
            iro.min_overdue_start as min_invoice_outstanding_at,
            iro.min_pending_start as min_invoice_pending_at,
            iro.min_processing_start as min_invoice_processing_at,
            oo.onboarding_check_list_completed_at,
            o.churn_predicted_at

        from
            organizations as o
            left join previous_3_month_revenue_comparison as pmrc3
                on o.organization_id = pmrc3.organization_id
            left join previous_6_month_revenue_comparison as pmrc6
                on o.organization_id = pmrc6.organization_id
            left join rolling_eor_terminations as ret
                on o.organization_id = ret.organization_id
            left join rolling_ic_terminations as rit
                on o.organization_id = rit.organization_id
            left join last_6_month_active_contracts as lsmac
                on o.organization_id = lsmac.organization_id
            left join current_payg_no_work_submitted as nws
                on o.organization_id = nws.organization_id
            left join invoice_report_organization as iro
                on o.organization_id = iro.organization_id
            left join organization_onboarding as oo
                on o.organization_id = oo.organization_id
    )

    select *
    from final

{% endsnapshot %}
