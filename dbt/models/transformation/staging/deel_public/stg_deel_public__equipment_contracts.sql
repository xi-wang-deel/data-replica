-- stg_deel_public__equipment_contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select

    -- IDs
    id as provided_equipment_id,
    contractid as contract_id,
    clientid as client_id,
    contractorid as contractor_id,
    rootid as root_id,


    -- Strings
    status,
    type,
    clientsignature as client_signature,
    contractorsignature as contractor_signature,

    -- Numerics

    -- Booleans
    active as is_active,

    -- Timestamps
    clientsignedat as client_signed_at,
    contractorsignedat as contractor_signed_at,
    effectivedate as effective_date,
    completedat as completed_at,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at

    -- Semi-structured data

from {{ source('deel_public', 'equipmentcontracts') }}
where not _fivetran_deleted and deletedat is null


