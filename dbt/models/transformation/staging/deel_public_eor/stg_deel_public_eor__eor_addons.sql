{{ config(
    materialized = "table",
    schema = "deel_public",
    tags = ['hourly', 'eor']
) }}

select

    -- IDs
    id as addon_id,
    eorteamid as eor_team_id,
    clientteamid as client_team_id,
    signed_for_eor_contract_id,
    clientid as client_id,
    employeeid as employee_id,

    -- Strings
    country,
    originalmsacontract as original_msa_contract_oid,
    type as addon_type,
    attachment,
    templatename as template_name,

    -- Numerics
    annexnumber as annex_number,

    -- Booleans
    isdeel as is_deel,

    -- Dates
    -- Timestamps
    contractorsignedat as contractor_signed_at,
    createdat as created_at,
    deletedat as deleted_at,
    signedat as deel_signed_at,
    effectivedate as effective_date,
    clientsignedat as client_signed_at,
    updatedat as updated_at

    -- Variants
    -- Custom

from {{ source('deel_public', 'eoraddons') }}
where _fivetran_deleted = false
