-- int_organization_spine_monthly

{{
  config(
    materialized = 'incremental',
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
        select max(date)::date from {{ this }}
    {% endset %}
    {%- set date_result = run_query(date_query) -%}
    {%- set max_date = date_result.columns[0].values()[0] -%}

    {{ log("Utilizing incremental materialization with date filtering.", True) }}
    {{ log("Date Filter Value: " ~ max_date, True) }}
{% elif execute %}
    {{ log("Running as table materialization.", True) }}
{% endif %}

------------

with organization_spine_daily as (
    select *
    from {{ ref('int_organization_spine_daily') }}
    where
    /* utilize date filter to only ingest the latest dimensions per month / or current date */
        (is_month_last_day_or_now = true
            or date = current_date - interval '1 day')

    {% if is_incremental() %} -- noqa
    /* utilize incremental flag for the date import, this way we ingest only data for the current month to perform transformations and insert */
        and date >= '{{ max_date }}' --noqa
    {% endif %}
),

final as (
    select
        date_trunc(month, date) as date,
        organization_id,
        account_id,
        account_owner_id,
        business_unit,
        primary_product_code,
        region,
        sub_region,
        segment
    from organization_spine_daily
    group by all
)

select
    {{ dbt_utils.generate_surrogate_key(['date', 'organization_id', 'business_unit', 'primary_product_code']) }}
        as unique_key,
    {{ dbt_utils.generate_surrogate_key(['date', 'organization_id']) }}
        as organization_month_key,
    *
from final
