-- stg_deel_public__equipments.sql
{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

select
    --IDs
    id as equipment_id,
    public_id,
    organization_id,
    created_by as client_id,
    device_id,

    --Strings
    type,
    type_other,
    model,
    serialnumber as serial_number,
    note,
    status,
    lost_notes,
    kept_notes,

    -- Booleans
    is_serial_generated,

    -- Timestamps
    created_at,
    updated_at,
    lost_at,
    kept_at

from {{ source('deel_public', 'equipments') }}
where not _fivetran_deleted and deletedat is null
