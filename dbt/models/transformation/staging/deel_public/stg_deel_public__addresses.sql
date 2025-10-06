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
        geo_code,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        coalesce(created_at, _record_merged_at)::timestamp_tz as created_at, --for null cases like address id 1914446
        coalesce(updated_at, _record_merged_at)::timestamp_tz as updated_at
        -- Semi-structured data

    from {{ source('deel_public_stream', 'addresses') }}
    where "_meta/op" != 'd'
)

select *
from final
