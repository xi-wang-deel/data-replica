-- stg_deel_cards__addresses.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as address_id,

        -- Strings
        country,
        zipcode as zip_code,
        address1,
        address2,
        city,
        state,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_cards', 'addresses') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
