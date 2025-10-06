-- stg_deel_public_eor__eor_addons.sql

{{ config(
    materialized = 'table',
    schema = 'deel_public',
    tags = ['hourly', 'eor']
) }}

with final as (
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
        contractorsignedat::timestamp_tz as deel_signed_at,
        createdat::timestamp_tz as created_at,
        deletedat::timestamp_tz as deleted_at,
        signedat::timestamp_tz as fully_signed_at,
        effectivedate::timestamp_tz as effective_date,
        clientsignedat::timestamp_tz as client_signed_at,
        updatedat::timestamp_tz as updated_at

        -- Variants
        -- Custom

    from {{ source('deel_public_stream', 'eoraddons') }}
    where "_meta/op" != 'd'
)

select *
from final
