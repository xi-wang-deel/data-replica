-- stg_compensation_management_public_stream__user_organizations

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
        user_id,
        deel_user_id,
        organization_id,

        -- Strings
         "_meta/op" as meta,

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
        flow_published_at

    from {{ source('compensation_management_public_stream', 'user_organizations') }}
)

select *
from final
