-- stg_deel_public_stream__hris_relationship_types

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
        id as hris_relationship_type_id,

        -- IDs
        public_id,
        external_id,
        role_public_id,
        organization_id,

        -- Strings
        name,
        parent_name,
        child_name,
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans
        is_mandatory,
        is_default,

        -- Dates

        -- Timestamps

        -- Semi-structured data


        -- Other
        flow_published_at,
        updated_at,
        created_at

    from {{ source('deel_public_stream', 'hris_relationship_types_live') }}
    where meta_op != 'd'
)

select *
from final
