-- stg_deel_public_stream__hris_profile_addresses_live

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source']
  )
}}

with final as (
    select
        -- Primary Key
        id as hris_profile_address_id,

        -- IDs
        work_location_id,
        contract_id,
        hris_profile_id,
        address_id,

        -- Strings
        "_meta/op" as meta_op,
        type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        created_at,
        flow_published_at

    from {{ source('deel_public_stream', 'hris_profile_addresses_live') }}
    where "_meta/op" != 'd'
)

select *
from final
