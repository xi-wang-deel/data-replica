-- int_accounting_integrations_events.sql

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
        integration_category,
        is_auto_sync_enabled,
        integration_created_at,
        integration_updated_at,
        integration_connected_at,
        integration_deleted_at

    from {{ ref('stg_deel_accounting__tmp_integrations') }}

),

-- resource sync attempts
resources as (

    select
        sync_attempt_id,
        integration_id,
        invoice_id,
        sync_resource_type,
        sync_attempt_status,
        plugin,
        is_invoice_synced,
        is_error,
        sync_attempt_created_at

    from {{ ref('stg_deel_accounting__tmp_resources') }}

),

final as (

    select
        integrations.integration_id,
        integrations.organization_id,
        resources.sync_attempt_id,
        resources.invoice_id,

        integrations.integration_name,
        integrations.integration_category,
        resources.sync_resource_type,
        resources.sync_attempt_status,
        resources.plugin,

        resources.is_error,
        resources.is_invoice_synced,
        iff(
            resources.is_invoice_synced = true
            or integrations.is_auto_sync_enabled = true,
            true, false
        ) as is_integration_used,
        integrations.is_auto_sync_enabled,

        resources.sync_attempt_created_at,
        iff(resources.is_invoice_synced = true, resources.sync_attempt_created_at, null) as invoice_synced_at,
        min(case when resources.is_invoice_synced = true then resources.sync_attempt_created_at end)
            over (partition by integrations.integration_id)
            as first_invoice_synced_at,
        integrations.integration_created_at,
        integrations.integration_connected_at,

        -- coalescing with integration_connected_at as proxy of auto-sync enabled time
        min(case
            when
                is_integration_used = true
                and integrations.integration_connected_at is not null
                then coalesce(resources.sync_attempt_created_at, integrations.integration_connected_at)
        end)
            over (partition by integrations.integration_id)
            as integration_activated_at,
        integrations.integration_deleted_at

    from integrations
        left join resources on integrations.integration_id = resources.integration_id

)

select * from final
