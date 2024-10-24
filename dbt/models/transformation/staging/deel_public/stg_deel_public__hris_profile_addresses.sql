-- stg_deel_public__hris_profile_addresses.sql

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
        id as hris_profile_address_id,
        address_id,
        hris_profile_id,
        -- Strings
        type,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_public', 'hris_profile_addresses') }}
    where _fivetran_deleted = false
)

select *
from final
