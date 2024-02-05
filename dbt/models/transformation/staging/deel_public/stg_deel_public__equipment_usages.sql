-- stg_deel_public__equipment_usages.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

select

    -- IDs
    id as equipment_usage_id,
    equipment_id,
    device_id,
    organization_id,
    public_id,

    -- Strings
    type,
    type_other,
    model,
    serial_number,
    note,
    rejection_note,
    status,
    lost_notes,
    kept_notes,

    -- Booleans
    modification as is_modification,
    show_on_agreement,

    -- Timestamps
    created_at,
    updated_at,
    ended_at,
    lost_at,
    kept_at,
    deleted_at

from {{ source('deel_public', 'equipment_usages') }}
where not _fivetran_deleted and deleted_at is null
