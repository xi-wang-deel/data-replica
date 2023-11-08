-- stg_deel_public__addresses.sql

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
        id as address_id,
        -- Strings
        street,
        city,
        state,
        zip,
        country,
        province,
        phone,
        callingcode as calling_code,
        geo_code
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data

    from {{ source('deel_public', 'addresses') }}
    where _fivetran_deleted = false
)

select *
from final
