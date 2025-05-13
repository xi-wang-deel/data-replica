-- stg_deel_public_stream__hris_teams_live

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
        id as hris_team_id,

        -- IDs
        organization_id,
        external_id_route,
        hris_org_structure_id,
        parent_id,
        external_id,

        -- Strings
        "_meta/op" as meta_op,
        name,
        name_route,

        -- Numerics
        display_order,

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        updated_at,
        flow_published_at,
        created_at

    from {{ source('deel_public_stream', 'hris_teams_live') }}
    where "_meta/op" != 'd'
)

select *
from final
