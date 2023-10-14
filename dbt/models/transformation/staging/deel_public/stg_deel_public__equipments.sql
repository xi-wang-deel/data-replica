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

    --Strings
    type,
    model,
    serialnumber as serial_number,
    note,
    rejectionnote as rejection_note,
    status,
    lost_notes,

    --Numerics

    -- Booleans
    modification as has_modification,
    show_on_agreement,

    -- Timestamps
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at,
    lost_at

from {{ source('deel_public', 'equipments') }}
where not _fivetran_deleted and deletedat is null


