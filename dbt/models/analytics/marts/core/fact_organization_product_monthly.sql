-- fact_organization_product_monthly.sql

{{
  config(
    materialized = 'incremental',
    transient = false,
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'core',
    unique_key = 'unique_key',
    incremental_strategy = 'delete+insert',
    on_schema_change = 'sync_all_columns',
    tags = ['daily', 'core', 'weekly_full_refresh']
  )
}}

/*  The macro below is for our incremental modeling for core models.
    Using the tag = 'weekly_full_refresh', we execute a full refresh weekly.
    On a daily schedule, we execute an incremental build using the lookback date value on each importing CTE to reduce the volume of records for joins and transformations.
    This lookback value is captured in the `date_query` value below.
    During the execution of the model, we will log the date value for reference. */

{%- if execute and is_incremental() -%} -- noqa
    {%- set date_query -%} -- noqa
        select date_trunc(month, max(reporting_month))::date - interval '1 month' from {{ this }} -- noqa
    {% endset %} -- noqa
    {%- set date_result = run_query(date_query) -%} -- noqa
    {%- set max_date = date_result.columns[0].values()[0] -%} -- noqa

    {{ log("Utilizing incremental materialization with date filtering.", True) }} -- noqa
    {{ log("Date Filter Value: " ~ max_date, True) }} -- noqa
{% elif execute %} -- noqa
    {{ log("Running as table materialization.", True) }} -- noqa
{% endif %} -- noqa


{% set opportunity_types = ['new_logo', 'expansion', 'cross_sell'] %}

-- Importing CTEs --
with active_org_date_spine as ( -- import date values (month only) for date spine
    select *
    from {{ ref('int_organization_spine_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

org_rev_monthly as ( -- import organization revenue metrics on monthly granularity (nrr, churn, contract contributing revenue, etc)
    select *
    from {{ ref('int_organization_revenue_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_engage_monthly as (
    select *
    from {{ ref('int_organization_engage_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_contracts_monthly as (
    select *
    from {{ ref('int_organization_contracts_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),


organization_payables_monthly as (
    select *
    from {{ ref('int_organization_payables_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_retention_monthly as (
    select *
    from {{ ref('int_retention_organization_product_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_product_realization_monthly as (
    select *
    from {{ ref('int_order_form_product_realization_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_won_order_forms_monthly as (
    select *
    from {{ ref('int_order_form_product_won_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_csat_monthly as (
    select *
    from {{ ref('int_organization_csat_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_gmv_monthly as (
    select *
    from {{ ref('int_organization_gmv_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_zd_tickets_monthly as (
    select *
    from {{ ref('int_organization_zd_tickets_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_ops_support_cases_monthly as (
    select *
    from {{ ref('int_organization_ops_support_cases_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_nps_monthly as (
    select *
    from {{ ref('int_organization_nps_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_decided_monthly as (
    select
        unique_key_w_org,
        sum(opportunities_won) as opportunities_won,
        sum(opportunities_decided) as opportunities_decided,
        sum(expected_mrr_won) as expected_mrr_won,
        sum(line_item_quantity_won) as line_item_quantity_won,
        {% for opportunity_type in opportunity_types %} -- noqa
            sum(opportunities_{{ opportunity_type }}_decided) as opportunities_{{ opportunity_type }}_decided, -- noqa
            sum(opportunities_{{ opportunity_type }}_won) as opportunities_{{ opportunity_type }}_won, -- noqa
            sum(expected_mrr_{{ opportunity_type }}_won) as expected_mrr_{{ opportunity_type }}_won, -- noqa
        {% endfor %} -- noqa
    from {{ ref('int_opportunity_decided_region_product_organization_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
    group by 1
),

organization_connectivity_product_metrics_monthly as (
    select *
    from {{ ref('int_connectivity_metrics_monthly') }}
    {% if is_incremental() %}
    where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

extra_features_monthly as (
    select *
    from {{ ref('int_organization_extra_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

workers_product_monthly as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id', 'business_unit', 'primary_product_code']) }} as unique_key,
        count(*) as count_active_hris_profiles
    from {{ ref('int_worker_product_monthly') }}
    where
        hris_profile_id != 'no_worker_attributed'
        and is_revenue_generating = true
    {% if is_incremental() %}
        and reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
    group by 1
),


final as ( -- join all aggregations together and use date spine to represent all days for organization
    select
        acods.unique_key,
        acods.organization_month_key,
        acods.reporting_month,
        acods.organization_id,
        acods.account_id,
        acods.account_owner_id,
        acods.business_unit,
        acods.primary_product_code,
        acods.region,
        acods.sub_region,
        acods.segment,

        -- Closed Won, Expected MRR, and Line Item Quantity metrics
        ocwm.opportunities_decided,
        ocwm.opportunities_won,
        ocwm.expected_mrr_won,
        ocwm.line_item_quantity_won,
        {% for opportunity_type in opportunity_types %}
            ocwm.opportunities_{{ opportunity_type }}_decided,
            ocwm.opportunities_{{ opportunity_type }}_won,
            ocwm.expected_mrr_{{ opportunity_type }}_won,
        {% endfor %}

        -- contracts
        ocm.contracts_active_monthly,
        ocm.contracts_active_eom,
        ocm.contracts_new,
        ocm.contracts_ended,

        -- terminations
        ocm.terminations_executed,
        ocm.terminations_addressable_executed,

        -- engage plugins active
        oem.engage_plugins_active_monthly,

        -- zd tickets volume
        oztm.zd_tickets_created,
        oztm.zd_tickets_reopened_by_end_user,
        oztm.zd_tickets_first_escalated,
        oztm.zd_tickets_solved,
        oztm.zd_tickets_first_solved,

        -- zd CSAT scores
        oztm.zd_csat_total_score,
        oztm.zd_csats,
        oztm.zd_positive_csats,
        oztm.zd_neutral_csats,
        oztm.zd_negative_csats,

        -- zd SLA breaches, counts and timings
        oztm.zd_frt_breaches,
        oztm.zd_frt_instances,
        oztm.zd_nrt_breaches,
        oztm.zd_nrt_instances,
        oztm.zd_total_business_seconds_used_to_fulfill_frt,
        oztm.zd_total_business_seconds_used_to_fulfill_nrt,

        -- OPS Support Cases counts
        oscm.total_ops_support_cases_created,
        oscm.total_ops_support_cases_created_payroll,
        oscm.is_top_1000_total_cases,
        oscm.is_top_1000_payroll_cases,

        -- nps scores
        onm.nps_rating_total,
        onm.nps_questions_answered,
        onm.nps_questions_answered_good,
        onm.nps_questions_answered_bad,
        onm.nps_questions_answered_neutral,

        -- csat ratings
        ocsatm.csat_reviews_submitted,
        ocsatm.csat_reviews_submitted_good,
        ocsatm.csat_reviews_submitted_bad,
        ocsatm.csat_reviews_submitted_neutral,

        -- organization payable metrics
        opm.contracts_payable,
        opm.contracts_payable_new,
        opm.contracts_payable_activated,
        opm.contracts_payable_deactivated,
        opm.has_contracts_payable_monthly,
        opm.has_contracts_payable_new_monthly,
        opm.is_organization_payable_monthly,

        -- gmv by issued_at date
        round(ogm.gmv_amount_usd_by_issue_date, 2) as gmv_amount_usd_by_issue_date,
        round(ogm.gmv_paid_amount_usd_by_issue_date, 2) as gmv_paid_amount_usd_by_issue_date,
        round(ogm.gmv_processing_amount_usd_by_issue_date, 2) as gmv_processing_amount_usd_by_issue_date,
        round(ogm.gmv_pending_amount_usd_by_issue_date, 2) as gmv_pending_amount_usd_by_issue_date,
        round(ogm.gmv_open_amount_usd_by_issue_date, 2) as gmv_open_amount_usd_by_issue_date,

        -- gmv by paid_at date
        round(ogm.gmv_amount_usd_by_paid_date, 2) as gmv_amount_usd_by_paid_date,
        round(ogm.gmv_paid_amount_usd_by_paid_date, 2) as gmv_paid_amount_usd_by_paid_date,
        round(ogm.gmv_processing_amount_usd_by_paid_date, 2) as gmv_processing_amount_usd_by_paid_date,

        -- revenue producing contracts
        rc.contracts_generating_revenue,

        -- revenues, MRR, & ARR
        rc.saas_revenue_usd,
        rc.saas_revenue_deel_governed_usd,
        rc.service_revenue_usd,
        rc.recurring_revenue_usd,
        rc.revenue_usd,
        rc.arr_usd,
        rc.new_logo_revenue_usd,
        rc.cross_sell_revenue_usd,
        rc.existing_business_revenue_usd,
        rc.existing_business_revenue_usd_mom,
        rc.new_logo_saas_revenue_usd,
        rc.cross_sell_saas_revenue_usd,
        rc.existing_business_saas_revenue_usd,
        rc.existing_business_saas_revenue_usd_mom,
        rc.contracts_generating_revenue > 0 as is_organization_generating_revenue_monthly,
        rc.is_organization_generating_saas_service_revenue_monthly,
        rc.saas_revenue_usd > 0 or rc.service_revenue_usd > 0 or ocm.contracts_active_monthly > 0 as is_organization_active_monthly,

        -- nrr and churn metrics
        rc.is_organization_new,
        rc.is_organization_cross_sell,
        orm.saas_revenue_usd_0m,
        orm.saas_revenue_usd_12m,
        orm.least_saas_revenue_usd_0m_12m,
        orm.revenue_usd_0m,
        orm.revenue_usd_12m,
        orm.least_revenue_usd_0m_12m,

        -- retention metrics for calculating MoM, YoY and definitive churn + win-back rate
        orm.products_churning_end_of_month,
        orm.products_active_start_of_month,
        orm.products_churned_end_of_month_after_active_12m,
        orm.products_active_12m,
        orm.products_churned_in_next_12m,
        orm.products_won_back_in_next_12m,
        orm.products_churning_end_of_month_orgs_above_500_usd,
        orm.products_active_start_of_month_orgs_above_500_usd,
        orm.products_churned_end_of_month_after_active_12m_orgs_above_500_usd,
        orm.products_active_12m_orgs_above_500_usd,
        orm.products_churned_in_next_12m_orgs_above_500_usd,
        orm.products_won_back_in_next_12m_orgs_above_500_usd,

        -- retention metrics based on saas revenue activity type
        orm.products_new_business_mom,
        orm.products_flat_mom,
        orm.products_price_up_mom,
        orm.products_price_down_mom,
        orm.products_at_risk_mom,
        orm.products_return_mom,
        orm.products_churn_mom,
        orm.products_win_back_mom,

        -- retention metrics for monthly and yearly MRR comparison based on saas revenue activity type
        orm.mrr_new_mom,
        orm.mrr_expanded_mom,
        orm.mrr_contracted_mom,
        orm.mrr_at_risk_mom,
        orm.mrr_returned_mom,
        orm.mrr_won_back_mom,
        orm.mrr_churned_mom,
        orm.mrr_expanded_yoy,
        orm.mrr_contracted_yoy,
        orm.mrr_churned_yoy,

        -- order form metrics
        oprm.committed_revenue_usd,
        oprm.committed_recurring_revenue_usd,
        oprm.net_realized_recurring_commitment_usd,
        oprm.gross_realized_recurring_commitment_usd,

        -- won order forms
        owofm.new_commit_tcv,
        owofm.new_commit_acv,
        owofm.new_commit_annual_run_rate_usd,
        owofm.renewal_tcv,
        owofm.renewal_acv,
        owofm.renewal_annual_run_rate_usd,

        -- Equity feature metrics
        coalesce(efm.has_equity_integration_active_monthly, false) as has_equity_integration_active_monthly,
        coalesce(efm.is_eor_equity_enabled_as_direct_grant_monthly, false) as is_eor_equity_enabled_as_direct_grant_monthly,
        coalesce(efm.is_eor_equity_enabled_as_deel_grant_monthly, false) as is_eor_equity_enabled_as_deel_grant_monthly,
        coalesce(efm.is_eor_equity_enabled_monthly, false) as is_eor_equity_enabled_monthly,

        -- Connectivity metrics
        coalesce(ocpmm.has_active_deel_integration, false) as has_active_deel_integration,
        coalesce(ocpmm.has_active_partner_integration, false) as has_active_partner_integration,
        coalesce(ocpmm.has_active_api_usage, false) as has_active_api_usage,
        coalesce(ocpmm.has_active_ai_usage, false) as has_active_ai_usage,
        ocpmm.count_active_deel_integrations,
        ocpmm.count_active_partner_integrations,
        ocpmm.count_api_requests,
        ocpmm.api_gmv_usd,
        ocpmm.count_webhook_subs,
        wpm.count_active_hris_profiles

    from active_org_date_spine as acods
        left join org_rev_monthly as rc
            on acods.unique_key = rc.unique_key
        left join organization_engage_monthly as oem
            on acods.unique_key = oem.unique_key
        left join organization_contracts_monthly as ocm
            on acods.unique_key = ocm.unique_key
        left join organization_payables_monthly as opm
            on acods.unique_key = opm.unique_key
        left join organization_retention_monthly as orm
            on acods.unique_key = orm.unique_key
        left join organization_product_realization_monthly as oprm
            on acods.unique_key = oprm.unique_key
        left join organization_won_order_forms_monthly as owofm
            on acods.unique_key = owofm.unique_key
        left join organization_csat_monthly as ocsatm
            on acods.unique_key = ocsatm.unique_key
        left join organization_gmv_monthly as ogm
            on acods.unique_key = ogm.unique_key
        left join organization_zd_tickets_monthly as oztm
            on acods.unique_key = oztm.unique_key
        left join organization_ops_support_cases_monthly as oscm
            on acods.unique_key = oscm.unique_key
        left join organization_decided_monthly as ocwm
            on acods.unique_key = ocwm.unique_key_w_org
        left join organization_nps_monthly as onm
            on acods.unique_key = onm.unique_key
        left join extra_features_monthly as efm
            on acods.organization_month_key = efm.unique_key
        left join organization_connectivity_product_metrics_monthly as ocpmm
            on acods.organization_month_key = ocpmm.unique_key
        left join workers_product_monthly as wpm
            on acods.unique_key = wpm.unique_key
)

select *
from final
