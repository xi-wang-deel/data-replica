-- stg_deel_public__equipment_contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

select

    -- IDs
    id as equipment_contract_id,
    contractid as contract_id,
    clientid as client_id,
    contractorid as contractor_id,
    hris_profile_id,
    rootid as root_id,
    organization_id,
    public_id,


    -- Strings
    status,
    type,
    worker_type,
    clientsignature as client_signature,
    worker_signature,
    notes,

    -- Numerics
    contract_version,

    -- Booleans
    active as is_active,
    was_initial_email_sent,

    -- Timestamps
    clientsignedat as client_signed_at,
    worker_signed_at,
    effectivedate as effective_date,
    completedat as completed_at,
    createdat as created_at,
    updatedat as updated_at,
    deletedat as deleted_at

    -- Semi-structured data

from {{ source('deel_public', 'equipmentcontracts') }}
where not _fivetran_deleted and deletedat is null
