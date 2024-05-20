-- dim_deel_engage_plugin_connections.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_engage',
    tags = ['hourly']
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
    from {{ ref('int_deel_engage_plugin_connections') }}
)

select *
from final
