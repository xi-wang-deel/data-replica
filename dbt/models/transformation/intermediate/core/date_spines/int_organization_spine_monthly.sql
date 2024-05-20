-- int_organization_spine_monthly.sql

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
    We execute two sets to establish variables:
        - current day of the week
        - lookback value of one rolling month from the max date in the existing table.

    We utilize the current day of the week to either build the model with or without a date filter.
    In the case that the current day of the week is Sunday/0 then we will not run the model with any incremental condition.
    This will mimic a full refresh of the data source.

    In the case that the day of the week is not Sunday, we execute an incremental build using the lookback date value on each importing CTE to reduce the volume of records for joins and transformations.
    During the execution of the model, we will log the date value for reference. */

{%- set date_query -%}
    select max(date)::date from {{ this }}
{% endset %}

{%- set current_day_of_week_query -%}
    select dayofweek(current_date)
{% endset %}

{%- if execute -%}
    {%- set date_result = run_query(date_query) -%}
    {%- set max_date = date_result.columns[0].values()[0] -%}

    {%- set current_day_of_week_results = run_query(current_day_of_week_query) -%}
    {%- set current_day_of_week = current_day_of_week_results.columns[0].values()[0] -%}
{% endif %}

{%- if execute and current_day_of_week != 0 -%}
    {{ log("Utilizing incremental materialization with date filtering.", True) }}
    {{ log("Date Filter Value: " ~ max_date, True) }}
{% elif execute %}
    {{ log("The current day of week is Sunday [" ~ current_day_of_week ~ "], materializing with NO date filtering (full refresh).", True) }}
{% endif %}

------------

with organization_spine_daily as (
    select *
    from {{ ref('int_organization_spine_daily') }}

    {% if is_incremental() and current_day_of_week != 0 %} -- noqa
    /* utilize incremental flag for the date import, this way we ingest only data for the current month to perform transformations and insert */
      where date >= '{{ max_date }}' --noqa
    {% endif %}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date_trunc(month, date)', 'organization_id', 'business_unit']) }} as unique_key,
        date_trunc(month, date) as date,
        organization_id,
        business_unit
    from organization_spine_daily
    group by all
)

select *
from final
