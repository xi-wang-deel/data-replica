-- stg_deel_public_stream__hris_org_structures_live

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
        id as hris_org_structure_id,
        organization_id,
        external_id,

        -- Strings
        name as org_structure_name,
        type as org_structure_type,

        -- Numerics

        -- Booleans
        enable_roles as are_roles_enabled,
        is_multiselect,

        -- Dates

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public_stream', 'hris_org_structures_live') }}
    where "_meta/op" != 'd'
)

select *
from final
