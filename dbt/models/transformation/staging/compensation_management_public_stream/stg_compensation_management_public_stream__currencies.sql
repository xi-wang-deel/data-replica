-- stg_compensation_management_public_stream__currencies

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
        organization_id,
        author_id,

        -- Strings
         "_meta/op" as meta,
        code,

        -- Numerics
        exchange_rate,

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at,

        -- Semi-structured data
        flow_document,

        -- Other
        created_at,
        updated_at,
        flow_published_at

    from {{ source('compensation_management_public_stream', 'currencies') }}
)

select *
from final
