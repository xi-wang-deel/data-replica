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
        -- IDs
        id as role_id,
        public_id as role_uuid,
        organization_id,
        hris_org_structure_id,

        -- Strings
        type as role_type,
        trim(name) as role_name,
        description as role_description,
        role_scope,

        -- Timestamps
        created_at as role_created_at,
        updated_at as role_updated_at,

        -- Semi-structured data
        permission_sets

    from {{ source('deel_public_stream', 'roles_live') }}
    where "_meta/op" != 'd'
)

select *
from final
