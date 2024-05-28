-- int_organization_spine_daily.sql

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

with date_base as (
    select *
    from {{ ref('dim_date') }}
    where
        date >= '2018-11-11'
        and date <= current_date() - interval '1 day'

        {% if is_incremental() and current_day_of_week != 0 %}
        /* utilize incremental flag for the date import, this way we ingest only a single day to perform transformations and insert */
          and date >= '{{ max_date }}' --noqa
        {% endif %}
),

orgs_with_placeholder as (
    /* import all organizations and add a placeholder for non attributed stats */
    select
        organization_id::text as organization_id,
        account_id,
        created_at,
        min_revenue_date,
        date_trunc(month, min_revenue_date)::date as min_revenue_month,
        least(created_at, min_revenue_date) as start_date
    from {{ ref('base_organization') }}

    union all

    select
        'no_organization_attributed' as organization_id,
        'n/a' as account_id,
        '2018-11-01'::date as created_at,
        '2018-11-01'::date as min_revenue_date,
        '2018-11-01'::date as min_revenue_month,
        '2018-11-01'::date as start_date
),

distinct_business_unit as (
    select distinct business_unit
    from {{ ref('business_units') }}

    union all

    select 'no_business_unit_attributed' -- temp union while we are developing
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
        {{ dbt_utils.generate_surrogate_key(['d.date', 'org.organization_id::text', 'org.business_unit']) }} as unique_key,
        d.date,
        d.is_week_last_day_or_now,
        d.is_month_last_day_or_now,
        d.is_quarter_last_day_or_now,
        d.is_year_last_day_or_now,
        org.organization_id::text as organization_id,
        org.account_id,
        org.business_unit
    from
        date_base as d
        inner join orgs_enhanced as org
            on d.date between org.start_date and current_date()
)

select *
from final
