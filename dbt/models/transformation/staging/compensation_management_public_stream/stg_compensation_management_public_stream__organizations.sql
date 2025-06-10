-- stg_compensation_management_public_stream__organizations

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
        deel_organization_id,

        -- Strings
        default_currency_code,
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
        updated_at,
        created_at,
        flow_published_at

    from {{ source('compensation_management_public_stream', 'organizations') }}
)

select *
from final
