-- int_accounting_integrations_sync_attempts.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_accounting',
    tags = ['hourly']
  )
}}

with integrations as (

    select
        integration_id,
        organization_id,
        integration_name,
        'accounting' as integration_category,
        integration_created_at,
        integration_connected_at

    from {{ ref('stg_deel_accounting__tmp_integrations') }}
    where
        integration_connected_at is not null
        and integration_deleted_at is null

),

-- all sync attempts
sync_attempts as (

    select
        sync_attempt_id,
        integration_id,
        invoice_id,
        sync_resource_type,
        error_message,
        is_synced,
        is_error,
        sync_attempt_created_at,
        sync_attempt_updated_at

    from {{ ref('stg_deel_accounting__tmp_resources') }}

),

-- Xero sync attempts
xero_syncs as (

    select
        bill_sync_attempt_id as sync_attempt_id,
        integration_id,
        invoice_id,
        sync_resource_type,
        error_message,
        is_synced,
        is_error,
        sync_attempt_created_at,
        sync_attempt_updated_at

    from {{ ref('int_xero_integration_sync_attempts') }}

),

stitched as (

    select *
    from sync_attempts
    union all
    select *
    from xero_syncs

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['stitched.sync_attempt_id', 'stitched.sync_attempt_created_at']) }} as pk,
        stitched.sync_attempt_id,
        integrations.integration_id,
        integrations.organization_id,
        stitched.invoice_id,
        integrations.integration_name,
        integrations.integration_category,
        stitched.sync_resource_type,
        stitched.error_message,
        stitched.is_synced,
        stitched.is_error,
        stitched.sync_attempt_created_at,
        stitched.sync_attempt_updated_at

    from integrations
        inner join stitched on integrations.integration_id = stitched.integration_id

)

select * from final
