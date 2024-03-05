-- fact_gp_integrations_sync_attempts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_integrations',
    tags = ['hourly'],
    enabled = false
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
        legal_entity_ids,
        integration_name,
        sync_resource_type,
        error_message,
        array_size(legal_entity_ids) as number_of_legal_entity_ids,
        timestampdiff('day', integration_created_at, integration_activated_at) as day_diff_from_created_to_activated,
        timestampdiff('day', integration_connected_at, integration_activated_at) as day_diff_from_connected_to_activated,
        row_number() over (partition by integration_id order by sync_attempt_created_at) as rn,
        is_synced,
        is_error,
        sync_attempt_created_at,
        sync_attempt_updated_at,
        integration_created_at,
        integration_connected_at,
        integration_activated_at,
        integration_deleted_at

    from gp

)

select * from final
