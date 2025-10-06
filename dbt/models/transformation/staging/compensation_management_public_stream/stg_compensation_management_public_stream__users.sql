-- stg_compensation_management_public_stream__users

{{
  config(
    materialized = 'view',
    schema = 'compensation_management_public_stream',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id,

        -- IDs

        -- Strings
        photo_url,
         "_meta/op" as meta,
        email,
        name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at,

        -- Semi-structured data
        flow_document,

        -- Other
        created_at,
        updated_at,
        disabled_at,
        flow_published_at

    from {{ source('compensation_management_public_stream', 'users') }}
)

select *
from final
