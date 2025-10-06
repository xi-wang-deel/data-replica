-- stg_deel_public_stream__hris_profile_nationalities_live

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
        id as hris_profile_nationality_id,

        -- IDs
        hris_profile_id,

        -- Strings
        code,
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        flow_published_at,
        created_at

    from {{ source('deel_public_stream', 'hris_profile_nationalities_live') }}
    where "_meta/op" != 'd'
)

select *
from final
