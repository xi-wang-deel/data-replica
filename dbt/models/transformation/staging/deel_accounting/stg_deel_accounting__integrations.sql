-- stg_deel_accounting__integrations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_accounting',
    tags = ['hourly','test-tag']
) }}

with final as (

    select
        -- IDs
        id::varchar as integration_id,
        public_id as integration_uuid,
        organization_id::varchar as organization_id,
        legalentityreference::varchar as legal_entity_id,
        coalesce(creatorreference, reference)::varchar as creator_profile_id,

        -- Strings
        lower(type) as integration_name,
        lower(status) as integration_status,
        'bookkeeping' as integration_category,

        -- Booleans
        iff(
            autosync_invoices = true
            or parse_json(data::varchar):icBillSyncPlugin:isAutoSyncEnabled = true
            or parse_json(data::varchar):eorBillSyncPlugin:isAutoSyncEnabled = true
            or parse_json(data::varchar):shieldBillSyncPlugin:isAutoSyncEnabled = true,
            true, false
        ) as is_auto_sync_enabled,
        "_meta/op" = 'd' as is_fivetran_deleted,
        --_fivetran_deleted as is_fivetran_deleted,

        -- Timestamps
        createdat::timestamp_tz as integration_created_at,
        updatedat::timestamp_tz as integration_updated_at,
        iff(status = 'READY' and activated_at is null, updatedat, activated_at)::timestamp_tz as integration_connected_at,
        iff("_meta/op" = 'd', _record_merged_at, null)::timestamp_tz as integration_deleted_at,
        _record_merged_at::timestamp_tz as fivetran_synced_at,

        -- Semi-structured data
        parse_json(data::varchar) as data_json

    from {{ source('deel_accounting_stream', 'integrations') }}
    where
        creator_profile_id not in ('PENDING_OAUTH2_CREATION_FLOW', 'INTERNAL') -- excluding wrong prod data
        and organization_id is not null
    
    -- NOTES
    -- Column 'AVOIDADJUSTMENTITEMS' (VARIANT) differs: Source='[]', Target='"[]"'

)

select * from final
