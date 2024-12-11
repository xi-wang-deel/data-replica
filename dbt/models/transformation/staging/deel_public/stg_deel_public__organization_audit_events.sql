-- stg_deel_public__organization_audit_events.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'organization_audit_event_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as organization_audit_event_id,
        audit_id,
        organization_id,
        profile_id as assignee_profile_id,
        entity_id,
        transaction_id,

        -- Strings
        table_name,
        actor_email as assigning_profile_email,
        deel_email,
        event_name,
        action,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced,
        changed_at,

        -- Semi-structured data
        payload,
        log_field_mapping_ids

    from {{ source('deel_public', 'organization_audit_events') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_org_id('organization_id') }}
)

select *
from final
