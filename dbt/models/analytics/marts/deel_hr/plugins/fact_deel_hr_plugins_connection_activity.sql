-- fact_deel_hr_plugins_connection_activity

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily', 'plugins']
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

legacy_and_plugin_platform as (
    select {{ dbt_utils.star(ref('int_deel_hr_plugin_connections'), except=['unique_key']) }}
    from {{ ref('int_deel_hr_plugin_connections') }}
),

joined as (

    select
        d.date,
        d.is_month_last_day_or_now,
        p.plugin_installation_id,
        p.status,
        p.plugin_id,
        p.app_name,
        p.organization_id,
        p.is_app_active,
        p.billing_plugins_enabled,
        p.billing_status_changed_at,
        p.billing_planned_stop_on_cycle_at,
        p.billing_committed_until_cycle_at,
        p.billing_created_at,
        p.is_slack_integration_installed,
        p.plugin_type,
        p.is_current_record,
        p.row_combination_valid_to as record_valid_to

    from date_spine as d
        left join legacy_and_plugin_platform as p
            on d.date between p.row_combination_valid_from::date and coalesce(p.row_combination_valid_to, current_date)
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'organization_id', 'plugin_id', 'record_valid_to']) }} as unique_key,
        *
    from joined
)

select * from final
