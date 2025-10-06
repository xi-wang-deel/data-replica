-- stg_deel_ats__activities

{{
  config(
    materialized = 'view',
    schema = 'deel_ats',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as activity_id,
        -- IDs

        -- Strings
        type_slug,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        created_at,
        updated_at

    from {{ source('deel_ats_stream', 'activities') }}
    where "_meta/op" != 'd'
)

select *
from final
