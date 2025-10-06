-- stg_deel_public_stream__hris_relationships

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
        id as hris_relationship_id,

        -- IDs
        external_id,
        hris_relationship_type_id,
        parent_hris_profile_id,
        child_hris_profile_id,
        public_id,
        organization_id,

        -- Strings
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data


        -- Other
        updated_at,
        created_at,
        flow_published_at

    from {{ source('deel_public_stream', 'hris_relationships_live') }}
    where meta_op != 'd'
)

select *
from final
