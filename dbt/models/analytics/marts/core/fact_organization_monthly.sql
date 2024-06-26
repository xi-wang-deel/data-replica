-- fact_organization_monthly.sql

{{
  config(
    materialized = 'incremental',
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

{%- if execute and is_incremental() -%}
    {%- set date_query -%}
        select date_trunc(month, max(date))::date - interval '1 month' from {{ this }}
    {% endset %}
    {%- set date_result = run_query(date_query) -%}
    {%- set max_date = date_result.columns[0].values()[0] -%}

    {{ log("Utilizing incremental materialization with date filtering.", True) }}
    {{ log("Date Filter Value: " ~ max_date, True) }}
{% elif execute %}
    {{ log("Running as table materialization.", True) }}
{% endif %}


-- Importing CTEs --
with active_org_date_spine as ( -- import date values (month only) for date spine
    select *
    from {{ ref('int_organization_spine_monthly') }}
    {% if is_incremental() %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_daily_stats as ( -- import for data points on organization level
    select *
    from {{ ref('fact_organization_daily') }}
    {% if is_incremental() %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

org_rev_monthly as ( -- import organization revenue metrics on monthly granularity (nrr, churn, contract contributing revenue, etc)
    select *
    from {{ ref('int_organization_revenue_monthly') }}
    {% if is_incremental() %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_engage_monthly as (
    select *
    from {{ ref('int_organization_engage_monthly') }}
    {% if is_incremental() %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_contracts_monthly as (
    select *
    from {{ ref('int_organization_contracts_monthly') }}
    {% if is_incremental() %}
      where date >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_monthly_agg as (
    select
        date_trunc(month, odc.date) as date_c,
        odc.organization_id,
        odc.business_unit,
        odc.primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['date_c', 'odc.organization_id', 'odc.business_unit', 'odc.primary_product_code']) }}
            as unique_key,

        -- count zd tickets
        sum(odc.zd_tickets_created) as zd_tickets_created,

        -- csat ratings
        sum(odc.csat_reviews_submitted) as csat_reviews_submitted,
        sum(odc.csat_reviews_submitted_good) as csat_reviews_submitted_good,
        sum(odc.csat_reviews_submitted_bad) as csat_reviews_submitted_bad,
        sum(odc.csat_reviews_submitted_neutral) as csat_reviews_submitted_neutral,

        -- invoices
        sum(odc.invoices_paid) as invoices_paid,
        sum(odc.invoice_paid_amount_usd) as invoice_paid_amount_usd,

        -- gmv
        sum(odc.gmv_amount_usd) as gmv_amount_usd,
        sum(odc.gmv_paid_amount_usd) as gmv_paid_amount_usd,
        sum(odc.gmv_processing_amount_usd) as gmv_processing_amount_usd,
        sum(odc.gmv_pending_amount_usd) as gmv_pending_amount_usd,
        sum(odc.gmv_open_amount_usd) as gmv_open_amount_usd,

        -- hr
        count(distinct case when odc.count_custom_data_reports > 0 then 'count_custom_data_reports' end)
        + count(distinct case when odc.count_custom_fields > 0 then 'count_custom_fields' end)
        + count(distinct case when odc.count_dashboards > 0 then 'count_dashboards' end)
        + count(distinct case when odc.count_direct_employees_logged_in > 0 then 'count_direct_employees_logged_in' end)
        + count(distinct case when odc.count_direct_employees_offboarded > 0 then 'count_direct_employees_offboarded' end)
        + count(distinct case when odc.count_direct_employees_onboarded > 0 then 'count_direct_employees_onboarded' end)
        + count(distinct case when odc.count_mass_edits > 0 then 'count_mass_edits' end)
        + count(distinct case when odc.count_number_of_workers_mass_edited > 0 then 'count_number_of_workers_mass_edited' end)
        + count(distinct case when odc.count_org_chart > 0 then 'count_org_chart' end)
        + count(distinct case when odc.count_time_offs > 0 then 'count_time_offs' end)
        + count(distinct case when odc.count_workflows_used > 0 then 'count_workflows_used' end) as sum_features_used

    from organization_daily_stats as odc
    group by 1, 2, 3, 4
),

final as ( -- join all aggregations together and use date spine to represent all days for organization
    select
        acods.unique_key,
        acods.organization_month_key,
        acods.date,
        acods.organization_id,
        acods.business_unit,
        acods.primary_product_code,
        acods.region,
        acods.sub_region,
        acods.segment,

        -- contracts
        ocm.contracts_active_monthly,
        ocm.contracts_new_monthly,

        -- terminations
        ocm.terminations_executed,
        ocm.terminations_addressable_executed,

        -- engage plugins active
        oem.engage_plugins_active_monthly,

        -- count zd tickets
        oacd.zd_tickets_created,

        -- csat ratings
        oacd.csat_reviews_submitted,
        oacd.csat_reviews_submitted_good,
        oacd.csat_reviews_submitted_bad,
        oacd.csat_reviews_submitted_neutral,

        -- contracts payable
        ocm.contracts_payable_monthly,

        -- invoices
        oacd.invoices_paid,
        round(oacd.invoice_paid_amount_usd, 2) as invoice_paid_amount_usd,

        -- gmv
        round(oacd.gmv_amount_usd, 2) as gmv_amount_usd,
        round(oacd.gmv_paid_amount_usd, 2) as gmv_paid_amount_usd,
        round(oacd.gmv_processing_amount_usd, 2) as gmv_processing_amount_usd,
        round(oacd.gmv_pending_amount_usd, 2) as gmv_pending_amount_usd,
        round(oacd.gmv_open_amount_usd, 2) as gmv_open_amount_usd,

        -- revenue producing contracts
        rc.contracts_generating_revenue,

        -- revenues, MRR, & ARR
        rc.saas_revenue_usd,
        rc.service_revenue_usd,
        rc.revenue_usd,
        rc.mrr_usd,
        rc.arr_usd,

        -- hr
        oacd.sum_features_used,

        ocm.is_organization_payable_monthly,
        rc.contracts_generating_revenue > 0 as is_organization_generating_revenue_monthly,
        rc.is_organization_generating_saas_service_revenue_monthly,
        rc.saas_revenue_usd > 0 or rc.service_revenue_usd > 0 or ocm.contracts_active_monthly > 0 as is_organization_active_monthly

    from
        active_org_date_spine as acods
        left join organization_monthly_agg as oacd
            on acods.unique_key = oacd.unique_key
        left join org_rev_monthly as rc
            on acods.unique_key = rc.unique_key
        left join organization_engage_monthly as oem
            on acods.unique_key = oem.unique_key
        left join organization_contracts_monthly as ocm
            on acods.unique_key = ocm.unique_key
)

select *
from final
