-- fact_organization_daily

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
        select date_trunc(month, max(reporting_date))::date - interval '1 month' from {{ this }} -- noqa
    {% endset %} -- noqa
    {%- set date_result = run_query(date_query) -%} -- noqa
    {%- set max_date = date_result.columns[0].values()[0] -%} -- noqa

    {{ log("Utilizing incremental materialization with date filtering.", True) }} -- noqa
    {{ log("Date Filter Value: " ~ max_date, True) }} -- noqa
{% elif execute %} -- noqa
    {{ log("Running as table materialization.", True) }} -- noqa
{% endif %} -- noqa


-- Importing CTEs --
with organization_spine_daily as ( -- bring in organization daily spine
    select *
    from {{ ref('int_organization_spine_daily') }}
    {% if is_incremental() %}
      where reporting_date >= '{{ max_date }}' -- noqa
    {% endif %}
),

contracts_active_by_org_by_day as (
    select *
    from {{ ref('int_organization_contracts_daily') }}
    {% if is_incremental() %}
      where reporting_date >= '{{ max_date }}' -- noqa
    {% endif %}
),

revenue_by_org_by_day as (
    select *
    from {{ ref('int_organization_revenue_daily') }}
    {% if is_incremental() %}
      where reporting_date >= '{{ max_date }}' -- noqa
    {% endif %}
),

invoices_paid_by_org_by_day as (
    select *
    from {{ ref('int_organization_invoices_paid_daily') }}
    {% if is_incremental() %}
      where reporting_date >= '{{ max_date }}' -- noqa
    {% endif %}
),

csat_ratings_by_org_by_day as (
    select *
    from {{ ref('int_organization_csat_daily') }}
    {% if is_incremental() %}
      where reporting_date >= '{{ max_date }}' -- noqa
    {% endif %}
),

zd_tickets_by_org_by_day as (
    select *
    from {{ ref('int_organization_zd_tickets_daily') }}
    {% if is_incremental() %}
      where reporting_date >= '{{ max_date }}' -- noqa
    {% endif %}
),

gmv_by_org_by_day as (
    select *
    from {{ ref('int_organization_gmv_daily') }}
    {% if is_incremental() %}
      where reporting_date >= '{{ max_date }}' -- noqa
    {% endif %}
),

engage_plugins_by_org_by_day as (
    select *
    from {{ ref('int_organization_engage_daily') }}
    {% if is_incremental() %}
      where reporting_date >= '{{ max_date }}' -- noqa
    {% endif %}
),

deel_hr_by_org_by_day as (
    select *
    from {{ ref('int_organization_deelhr_daily') }}
    {% if is_incremental() %}
      where reporting_date >= '{{ max_date }}' -- noqa
    {% endif %}
),

final as ( -- join all activity tables to the data spine
    select
        {{ dbt_utils.generate_surrogate_key(['dos.reporting_date', 'dos.organization_id', 'dos.business_unit', 'dos.primary_product_code']) }}
            as unique_key,
        dos.reporting_date,
        dos.is_week_last_day_or_now,
        dos.is_month_last_day_or_now,
        dos.is_quarter_last_day_or_now,
        dos.is_year_last_day_or_now,
        dos.organization_id,
        dos.account_id,
        dos.account_owner_id,
        dos.business_unit,
        dos.primary_product_code,
        dos.region,
        dos.sub_region,
        dos.segment,

        -- contracts
        caod.contracts_active_daily,
        caod.contracts_new,
        caod.contracts_ended,

        -- terminations
        caod.terminations_executed,
        caod.terminations_addressable_executed,

        -- engage plugins active
        ep.engage_plugins_active_daily,

        -- zd tickets
        zd_tickets.zd_tickets_created,
        zd_tickets.zd_tickets_first_escalated,

        -- csat ratings
        csat.csat_reviews_submitted,
        csat.csat_reviews_submitted_good,
        csat.csat_reviews_submitted_bad,
        csat.csat_reviews_submitted_neutral,

        -- invoices
        ipod.invoices_paid,
        round(ipod.invoice_paid_amount_usd, 2) as invoice_paid_amount_usd,

        -- gmv
        round(gmv.gmv_amount_usd, 2) as gmv_amount_usd,
        round(gmv.gmv_paid_amount_usd, 2) as gmv_paid_amount_usd,
        round(gmv.gmv_processing_amount_usd, 2) as gmv_processing_amount_usd,
        round(gmv.gmv_pending_amount_usd, 2) as gmv_pending_amount_usd,
        round(gmv.gmv_open_amount_usd, 2) as gmv_open_amount_usd,

        -- revenues, MRR, & ARR
        rod.saas_revenue_usd,
        rod.service_revenue_usd,
        rod.revenue_usd,
        rod.arr_usd,

        -- boolean check
        rod.is_organization_generating_saas_service_revenue_daily,
        rod.saas_revenue_usd > 0 or rod.service_revenue_usd > 0 or caod.contracts_active_daily > 0 as is_organization_active_daily,

        -- deel hr
        deel_hr.is_deel_hr_feature_active_on_date,
        deel_hr.daily_sum_features_used

    from organization_spine_daily as dos
        left join contracts_active_by_org_by_day as caod
            on dos.unique_key = caod.unique_key
        left join revenue_by_org_by_day as rod
            on dos.unique_key = rod.unique_key
        left join invoices_paid_by_org_by_day as ipod
            on dos.unique_key = ipod.unique_key
        left join csat_ratings_by_org_by_day as csat
            on dos.unique_key = csat.unique_key
        left join zd_tickets_by_org_by_day as zd_tickets
            on dos.unique_key = zd_tickets.unique_key
        left join gmv_by_org_by_day as gmv
            on dos.unique_key = gmv.unique_key
        left join engage_plugins_by_org_by_day as ep
            on dos.unique_key = ep.unique_key
        left join deel_hr_by_org_by_day as deel_hr
            on dos.unique_key = deel_hr.unique_key
)

select *
from final
