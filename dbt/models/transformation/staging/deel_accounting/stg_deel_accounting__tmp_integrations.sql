-- stg_deel_accounting__tmp_integrations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_accounting',
    tags = ['hourly']
) }}

with final as (

    select
        -- IDs
        id::varchar as integration_id,
        public_id as integration_uuid,
        organizationreference::varchar as organization_id,
        legalentityreference::varchar as legal_entity_id,
        coalesce(creatorreference, reference)::varchar as creator_profile_id,

        -- Strings
        lower(type) as integration_name,
        lower(status) as integration_status,
        'bookkeeping' as integration_category,

        -- Booleans
        iff(
            autosync_invoices = true
            or data:icBillSyncPlugin:isAutoSyncEnabled = true
            or data:eorBillSyncPlugin:isAutoSyncEnabled = true
            or data:shieldBillSyncPlugin:isAutoSyncEnabled = true,
            true, false
        ) as is_auto_sync_enabled,
        _fivetran_deleted as is_fivetran_deleted,

        -- Timestamps
        createdat::timestamp as integration_created_at,
        updatedat::timestamp as integration_updated_at,
        iff(status = 'READY' and activated_at is null, updatedat, activated_at)::timestamp as integration_connected_at,
        iff(is_fivetran_deleted = true, coalesce(deletedat, _fivetran_synced), null)::timestamp as integration_deleted_at,
        _fivetran_synced as fivetran_synced_at,

        -- Semi-structured data
        data as data_json

    from {{ source('deel_accounting', 'integrations') }}
    where
        creator_profile_id not in ('PENDING_OAUTH2_CREATION_FLOW', 'INTERNAL') -- excluding wrong prod data
        and organization_id is not null

)

select * from final
