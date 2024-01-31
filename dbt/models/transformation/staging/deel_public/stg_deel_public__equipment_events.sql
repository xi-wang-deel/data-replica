-- stg_deel_public__equipment_events.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

select

    -- IDs
    id as equipment_event_id,
    equipment_id,
    equipment_usage_id,
    equipment_contract_id,
    public_id,
    requester_profile_id,

    -- Strings
    type,

    -- Timestamps
    created_at

from {{ source('deel_public', 'equipment_events') }}
where not _fivetran_deleted
