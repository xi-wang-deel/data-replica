-- stg_deel_public_stream__addresses

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as address_id,

        -- IDs
        valid,

        -- Strings
        country,
        geo_code,
        city,
        province,
        street,
        "_meta/op" as meta_op,
        line_two,
        state,
        phone,
        zip,
        callingcode,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        flow_published_at,
        created_at,
        updated_at

    from {{ source('deel_public_stream', 'addresses_live') }}
    where "_meta/op" != 'd'
)

select *
from final
