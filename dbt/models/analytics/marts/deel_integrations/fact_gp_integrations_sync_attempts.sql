-- fact_gp_integrations_sync_attempts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_integrations',
    tags = ['hourly']
) }}

with gp as (

    select *
    from {{ ref('int_hr_integrations_sync_attempts') }}
    where
        sync_resource_type in ('gp_employee', 'gp_expense', 'gp_time_off')
        and is_gp_plugin_enabled

),

final as (

    select
        sync_attempt_id,
        integration_id,
        organization_id,
        gp_external_employee_id,
        integration_name,
        sync_resource_type,
        error_message,
        is_synced,
        is_error,
        sync_attempt_created_at,
        sync_attempt_updated_at

    from gp

)

select * from final
