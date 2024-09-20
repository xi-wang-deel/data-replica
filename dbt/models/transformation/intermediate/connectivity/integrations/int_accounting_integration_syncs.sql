-- int_accounting_integration_syncs.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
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

all_syncs as (

    select
        event_id as sync_id,
        resource_id,
        integration_id,
        legal_entity_id,
        event_status as sync_status,
        event_type as sync_item,
        error_message,
        error_type,
        accounting_plugin,
        is_synced,
        is_error,
        is_invoice,
        is_gl,
        is_deleted,
        event_created_at as sync_created_at

    from {{ ref('stg_deel_integrations__events') }}
    where event_category = 'sync'

),

xero_syncs as (

    select
        sync_id,
        resource_id,
        integration_id,
        null as legal_entity_id,
        sync_status,
        sync_item,
        error_message,
        error_type,
        'invoice_sync' as accounting_plugin,
        is_synced,
        is_error,
        true as is_invoice,
        false as is_gl,
        false as is_deleted,                -- deleted rows excluded in this table, hence it is false
        sync_updated_at as sync_created_at  -- data gets updated in this table, hence taking sync_updated_at

    from {{ ref('int_xero_syncs') }}
    where sync_status != 'sync_ignored'  -- exclude ignored syncs, only 42 rows

),

stitched as (

    select *
    from all_syncs
    union all
    select *
    from xero_syncs

),

final as (

    select
        stitched.sync_id,
        stitched.resource_id,
        integrations.integration_id,
        integrations.old_integration_id,
        integrations.organization_id,
        stitched.legal_entity_id,
        integrations.integration_name,
        integrations.integration_category,
        stitched.sync_status,
        stitched.sync_item,
        stitched.error_message,
        stitched.error_type,
        stitched.accounting_plugin,
        stitched.is_synced,
        stitched.is_error,
        stitched.is_invoice,
        stitched.is_gl,
        stitched.is_deleted,
        iff(stitched.is_invoice = true and stitched.is_synced = true, stitched.sync_created_at, null) as invoice_synced_at,
        stitched.sync_created_at

    from integrations
        inner join stitched   -- can include old or current id's
            on
                integrations.integration_id = stitched.integration_id
                or integrations.old_integration_id = stitched.integration_id

)

select *
from final
