-- stg_deel_public__contract_addresses.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as contract_address_id,
        contract_id, 
        address_id
        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data

    from {{ source('deel_public', 'contract_addresses') }}
    where _fivetran_deleted = false
)

select *
from final
