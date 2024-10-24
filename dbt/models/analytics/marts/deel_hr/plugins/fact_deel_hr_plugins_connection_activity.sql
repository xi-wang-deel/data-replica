-- fact_deel_hr_plugins_connection_activity

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['hourly', 'plugins']
    )
}}

with date_spine as (
    select
        date_trunc(day, date) as date,
        case
            when date = last_day(date) and date_trunc('month', date) != date_trunc('month', current_date()) then 1
            when date = current_date() then 1
            else 0
        end as is_month_last_day_or_now
    from {{ ref('dim_date') }}
    where
        date <= current_date()
        and date > '2020-10-19'
),

plugin_connections as (
    select *
    from {{ ref('int_deel_hr_plugin_connections') }}
    where created_at is not null
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'pc.plugin_installation_id']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        pc.plugin_installation_id,
        pc.status,
        pc.app_name,
        pc.organization_id
    from
        date_spine as d
        left join plugin_connections as pc
            on d.date between pc.created_at and coalesce(pc.plugin_end_date, current_date)
)

select *
from final
