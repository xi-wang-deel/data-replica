-- stg_deel_mobility_stream__vendors

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility_stream',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as vendor_id,

        -- IDs
        organization_id,
        organization_public_id,

        -- Strings
        name,
        "_meta/op" as meta,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at,

        -- Semi-structured data
        flow_document,

        -- Other
        flow_published_at,
        created_at,
        updated_at

    from {{ source('deel_mobility_stream', 'vendors') }}
)

select *
from final
