-- int_organization_product_spine_daily.sql

{{
  config(
    materialized = 'incremental',
    transient = false,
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
        select max(reporting_date)::date from {{ this }} -- noqa
    {% endset %} -- noqa
    {%- set date_result = run_query(date_query) -%} -- noqa
    {%- set max_date = date_result.columns[0].values()[0] -%} -- noqa

    {{ log("Utilizing incremental materialization with date filtering.", True) }} -- noqa
    {{ log("Date Filter Value: " ~ max_date, True) }} -- noqa
{% elif execute %} -- noqa
    {{ log("Running as table materialization.", True) }} -- noqa
{% endif %} -- noqa

------------

with date_base as (
    select *
    from {{ ref('int_date') }}
    where
        date >= '2018-11-11'
        and date <= current_date() - interval '1 day'

    {% if is_incremental() %}
        /* utilize incremental flag for the date import, this way we ingest only a single day to perform transformations and insert */
        and date >= '{{ max_date }}' --noqa
    {% endif %}
),

orgs_with_placeholder as (
    /* import all organizations and add a placeholder for non attributed stats */
    select
        organization_id::text as organization_id,
        account_id,
        coalesce(owner_id, 'no_owner_found') as account_owner_id,
        coalesce(account_owner_region, 'no_region_attributed') as region,
        coalesce(account_owner_sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(account_owner_segment, 'no_segment_attributed') as segment,
        created_at,
        min_revenue_date,
        date_trunc(month, min_revenue_date)::date as min_revenue_month,
        least_ignore_nulls(created_at::date, min_revenue_date) as start_date
    from {{ ref('base_organization') }} -- noqa

    union all

    select
        'no_organization_attributed' as organization_id,
        'n/a' as account_id,
        'no_owner_found' as account_owner_id,
        'no_region_attributed' as region,
        'no_sub_region_attributed' as sub_region,
        'no_segment_attributed' as segment,
        '2018-11-01'::date as created_at,
        '2018-11-01'::date as min_revenue_date,
        '2018-11-01'::date as min_revenue_month,
        '2018-11-01'::date as start_date
),

distinct_business_unit as (
    select distinct
        business_unit,
        coalesce(primary_product_code, 'no_primary_product_attributed') as primary_product_code
    from {{ ref('stg_seeds_business_units') }}

    union

    select distinct
        business_unit,
        'no_primary_product_attributed' as primary_product_code
    from {{ ref('stg_seeds_business_units') }}

    union all

    select -- temp union while we are developing
        'no_business_unit_attributed' as business_unit,
        'no_primary_product_attributed' as primary_product_code
),

orgs_enhanced as (
    select
        orgs_with_placeholder.*,
        distinct_business_unit.*
    from
        orgs_with_placeholder
        left join distinct_business_unit
),

final as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(['d.date', 'org.organization_id::text', 'org.business_unit', 'org.primary_product_code']) }}
            as unique_key,
        d.date as reporting_date,
        d.is_week_last_day_or_now,
        d.is_month_last_day_or_now,
        d.is_quarter_last_day_or_now,
        d.is_year_last_day_or_now,
        org.organization_id::text as organization_id,
        org.account_id,
        org.account_owner_id,
        org.business_unit,
        org.primary_product_code,
        org.region,
        org.sub_region,
        org.segment
    from
        date_base as d
        inner join orgs_enhanced as org
            on d.date between org.start_date and current_date()
)

select *
from final
