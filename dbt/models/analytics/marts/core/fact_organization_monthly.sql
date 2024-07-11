-- fact_organization_monthly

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


-- Importing CTEs --
with active_org_date_spine as ( -- import date values (month only) for date spine
    select *
    from {{ ref('int_organization_spine_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_daily_stats as ( -- import for data points on organization level
    select *
    from {{ ref('fact_organization_daily') }}
    {% if is_incremental() %}
      where reporting_date >= '{{ max_date }}' -- noqa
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

organization_golden_deel_monthly as (
    select *
    from {{ ref('int_organization_golden_deel_monthly') }}
    {% if is_incremental() %}
      where reporting_month >= '{{ max_date }}' -- noqa
    {% endif %}
),

organization_monthly_agg as (
    select
        date_trunc(month, odc.reporting_date) as date_c,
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

        -- gmv
        sum(odc.gmv_amount_usd) as gmv_amount_usd,
        sum(odc.gmv_paid_amount_usd) as gmv_paid_amount_usd,
        sum(odc.gmv_processing_amount_usd) as gmv_processing_amount_usd,
        sum(odc.gmv_pending_amount_usd) as gmv_pending_amount_usd,
        sum(odc.gmv_open_amount_usd) as gmv_open_amount_usd

    from organization_daily_stats as odc
    group by 1, 2, 3, 4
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

        -- contracts
        ocm.contracts_active_monthly,
        ocm.contracts_new,
        ocm.contracts_ended,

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

        -- organization payable metrics
        opm.contracts_payable,
        opm.has_contracts_payable_monthly,
        opm.is_organization_payable_monthly,
        opm.is_organization_paid_monthly,

        -- golden deel
        ogdm.golden_deel_points,
        ogdm.is_organization_golden,

        -- invoices
        opm.invoices_issued,
        round(opm.invoice_issued_amount_usd, 2) as invoice_issued_amount_usd,
        opm.invoices_paid,
        round(opm.invoice_paid_amount_usd, 2) as invoice_paid_amount_usd,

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
        rc.arr_usd,
        rc.contracts_generating_revenue > 0 as is_organization_generating_revenue_monthly,
        rc.is_organization_generating_saas_service_revenue_monthly,
        rc.saas_revenue_usd > 0 or rc.service_revenue_usd > 0 or ocm.contracts_active_monthly > 0 as is_organization_active_monthly,

        -- nrr and churn metrics
        coalesce(orm.organization_revenue_status = 'new_business', false) as is_organization_new,
        orm.saas_revenue_usd_0m,
        orm.saas_revenue_usd_12m,
        orm.revenue_usd_0m,
        orm.revenue_usd_12m,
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
        orm.products_won_back_in_next_12m_orgs_above_500_usd
    from active_org_date_spine as acods
        left join organization_monthly_agg as oacd
            on acods.unique_key = oacd.unique_key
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
        left join organization_golden_deel_monthly as ogdm
            on acods.unique_key = ogdm.unique_key
)

select *
from final
