-- int_hr_integrations_sync_attempts.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['hourly']
  )
}}

-- hris integrations
with integrations as (

    select
        integration_id,
        organization_id,
        integration_name,
        integration_category,
        integration_created_at,
        integration_activated_at,
        integration_connected_at,
        integration_deleted_at

    from {{ ref('int_integrations_base') }}
    where
        integration_category = 'hris'
        and integration_connected_at is not null

),

-- GP plugin enabled integrations
gp_integrations as (

    select
        integration_id,
        legal_entity_ids,
        is_gp_plugin_enabled

    from {{ ref('stg_deel_hr__integrations') }}
    where
        is_gp_plugin_enabled
        and status = 'ready'

),

sync_attempts as (

    select
        resource_id as sync_attempt_id,
        integration_id,
        gp_external_employee_id,
        type as sync_resource_type,
        error_message,
        is_synced,
        is_error,
        created_at as sync_attempt_created_at,
        updated_at as sync_attempt_updated_at

    from {{ ref('stg_deel_hr__resources') }}
    where _fivetran_deleted = false

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['sync_attempts.sync_attempt_id', 'sync_attempts.sync_attempt_created_at']) }} as pk,
        sync_attempts.sync_attempt_id,
        integrations.integration_id,
        integrations.organization_id,
        sync_attempts.gp_external_employee_id,
        gp_integrations.legal_entity_ids,
        integrations.integration_name,
        integrations.integration_category,
        sync_attempts.sync_resource_type,
        sync_attempts.error_message,
        sync_attempts.is_synced,
        sync_attempts.is_error,
        sync_attempts.is_resource_active,
        gp_integrations.is_gp_plugin_enabled,
        sync_attempts.sync_attempt_created_at,
        sync_attempts.sync_attempt_updated_at,
        integrations.integration_created_at,
        integrations.integration_connected_at,
        integrations.integration_activated_at,
        integrations.integration_deleted_at

    from integrations
        inner join sync_attempts on integrations.integration_id = sync_attempts.integration_id
        left join gp_integrations on integrations.integration_id = gp_integrations.integration_id

)

select * from final
