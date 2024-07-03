-- int_xero_syncs.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_accounting',
    tags = ['hourly'],
  )
}}

-- Xero integrations
with integrations as (

    select
        integration_id,
        old_integration_id,
        organization_id,
        integration_name,
        integration_category

    from {{ ref('int_integrations_base') }}
    where
        integration_name = 'xero'
        and integration_connected_at is not null

),

syncs as (

    select
        bill_sync_attempt_id as resource_id,
        integration_id as old_integration_id,
        invoice_id,
        -- mapping cases where sync failed without error to sync_ignored
        iff(sync_attempt_status = 'sync_failed' and is_error = false, 'sync_ignored', sync_attempt_status) as sync_status,
        sync_resource_type as sync_item,
        error_message,
        error_type,
        is_error,
        is_synced,
        sync_attempt_created_at as sync_created_at,
        sync_attempt_updated_at as sync_updated_at

    from {{ ref('stg_deel_accounting__bills') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['syncs.resource_id', 'syncs.sync_created_at']) }} as sync_id,
        syncs.resource_id,
        integrations.integration_id,
        integrations.old_integration_id,
        syncs.invoice_id,
        integrations.organization_id,
        integrations.integration_name,
        integrations.integration_category,
        syncs.sync_status,
        syncs.sync_item,
        syncs.error_message,
        syncs.error_type,
        syncs.is_synced,
        syncs.is_error,
        syncs.sync_created_at,
        syncs.sync_updated_at

    from integrations
        inner join syncs on integrations.old_integration_id = syncs.old_integration_id

)

select *
from final
