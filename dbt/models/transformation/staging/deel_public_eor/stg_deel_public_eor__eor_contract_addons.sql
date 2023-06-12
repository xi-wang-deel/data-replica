-- stg_deel_public_eor__eor_contract_addons.sql
{{ config(
    materialized = "table",
    schema = "deel_public",
    tags = ['hourly', 'eor']
) }}

select

    -- IDs
    _fivetran_id as unique_id,
    eoraddonid as addon_id,
    eorcontractid as eor_contract_id

from {{ source('deel_public', 'eorcontractaddons') }}
where _fivetran_deleted = false
