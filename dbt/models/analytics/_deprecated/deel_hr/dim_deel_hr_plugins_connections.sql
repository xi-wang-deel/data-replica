-- dim_deel_hr_plugins_connections

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['hourly', 'plugins'],
    enabled = false
    )
}}

with final as (
    select
        plugin_installation_id,
        organization_id,
        plugin_id,
        app_name,
        status,
        is_app_active as is_active,
        billing_created_at as created_at,
        billing_planned_stop_on_cycle_at as planned_stop_on_cycle_at,
        billing_committed_until_cycle_at as committed_until_cycle_at,
        row_combination_valid_to as plugin_end_date
    from {{ ref('int_deel_hr_plugin_connections') }}
    where plugin_type = 'legacy_plugins' and is_current_record = true
)

select *
from final