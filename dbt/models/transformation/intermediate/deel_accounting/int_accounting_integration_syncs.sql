-- int_accounting_integration_syncs.sql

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
        old_integration_id,
        organization_id,
        integration_name,
        integration_category

    from {{ ref('int_integrations_base') }}
    where
        integration_category = 'accounting'
        and integration_connected_at is not null

),

syncs as (

    select
        event_id as sync_id,
        resource_id,
        integration_id,
        event_status as sync_status,
        event_type as sync_item,
        error_message,
        accounting_plugin,
        is_synced,
        is_error,
        is_invoice,
        is_deleted,
        event_created_at as sync_created_at

    from {{ ref('stg_deel_integrations__events') }}
    where event_category = 'sync'

),

final as (

    select
        syncs.sync_id,
        syncs.resource_id,
        integrations.integration_id,
        integrations.old_integration_id,
        integrations.organization_id,
        integrations.integration_name,
        integrations.integration_category,
        syncs.sync_status,
        syncs.sync_item,
        syncs.error_message,
        syncs.accounting_plugin,
        syncs.is_synced,
        syncs.is_error,
        syncs.is_invoice,
        syncs.is_deleted,
        iff(syncs.is_invoice = true and syncs.is_synced = true, syncs.sync_created_at, null) as invoice_synced_at,
        syncs.sync_created_at

    from integrations
        inner join syncs on integrations.old_integration_id = syncs.integration_id

)

select * from final
