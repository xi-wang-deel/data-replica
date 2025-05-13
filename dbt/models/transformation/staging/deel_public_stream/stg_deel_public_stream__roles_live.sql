-- stg_deel_public_stream__roles_live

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
        id as role_id,

        -- IDs
        public_id,
        hris_org_structure_id,
        organization_id,

        -- Strings
        "_meta/op" as meta_op,
        description,
        name,
        role_scope,
        role,
        type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
        permission_sets,

        -- Other
        flow_published_at,
        created_at,
        updated_at

    from {{ source('deel_public_stream', 'roles_live') }}
    where "_meta/op" != 'd'
)

select *
from final
