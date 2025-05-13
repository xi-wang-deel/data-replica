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
        -- Primary Key
        id as hris_org_structure_id,

        -- IDs
        external_id,
        last_auto_gen_external_id,
        auto_gen_hris_teams_external_id,
        organization_id,

        -- Strings
        "_meta/op" as meta_op,
        name,
        type,

        -- Numerics

        -- Booleans
        enable_roles,
        is_mandatory,
        is_multiselect,

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        updated_at,
        flow_published_at,
        created_at

    from {{ source('deel_public_stream', 'hris_org_structures_live') }}
    where "_meta/op" != 'd'
)

select *
from final
