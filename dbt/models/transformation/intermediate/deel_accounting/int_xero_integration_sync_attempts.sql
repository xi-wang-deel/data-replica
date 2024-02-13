-- int_xero_integration_sync_attempts.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_accounting',
    tags = ['hourly']
  )
}}

-- Xero integrations
with integrations as (

    select
        integration_id,
        organization_id,
        integration_name,
        'accounting' as integration_category,
        is_auto_sync_enabled,
        integration_created_at,
        integration_connected_at

    from {{ ref('stg_deel_accounting__tmp_integrations') }}
    where
        integration_name = 'xero'
        and integration_connected_at is not null
        and integration_deleted_at is null

),

sync_attempts as (

    select
        bill_sync_attempt_id,
        integration_id,
        invoice_id,
        sync_attempt_status,
        sync_resource_type,
        error_message,
        is_error,
        is_synced,
        sync_attempt_created_at,
        sync_attempt_updated_at

    from {{ ref('stg_deel_accounting__bills') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['sync_attempts.bill_sync_attempt_id', 'sync_attempts.sync_attempt_created_at']) }} as pk,
        sync_attempts.bill_sync_attempt_id,
        integrations.integration_id,
        sync_attempts.invoice_id,
        integrations.organization_id,
        integrations.integration_name,
        integrations.integration_category,
        sync_attempts.sync_resource_type,
        sync_attempts.error_message,
        sync_attempts.is_synced,
        sync_attempts.is_error,
        sync_attempts.sync_attempt_created_at,
        sync_attempts.sync_attempt_updated_at

    from integrations
        inner join sync_attempts on integrations.integration_id = sync_attempts.integration_id

)

select * from final
