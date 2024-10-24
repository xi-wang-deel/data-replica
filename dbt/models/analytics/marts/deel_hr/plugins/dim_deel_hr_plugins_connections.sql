-- dim_deel_hr_plugins_connections

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['hourly', 'plugins']
    )
}}

with final as (
    select
        plugin_installation_id,
        organization_id,
        plugin_id,
        app_name,
        status,
        is_active,
        created_at,
        planned_stop_on_cycle_at,
        committed_until_cycle_at,
        plugin_end_date
    from {{ ref('int_deel_hr_plugin_connections') }}
)

select *
from final
