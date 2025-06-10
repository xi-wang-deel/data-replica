-- stg_compensation_management_public_stream__job_families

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
        job_family_group_id,

        -- Strings
        description,
         "_meta/op" as meta,
        name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at,

        -- Semi-structured data
        flow_document,

        -- Other
        updated_at,
        flow_published_at,
        created_at

    from {{ source('compensation_management_public_stream', 'job_families') }}
)

select *
from final
