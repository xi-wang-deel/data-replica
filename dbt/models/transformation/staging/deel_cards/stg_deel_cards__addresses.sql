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
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        deletedat::timestamp_tz as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_cards_stream', 'addresses') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
