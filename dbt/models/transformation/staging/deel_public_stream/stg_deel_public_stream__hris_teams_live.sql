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
        -- IDs
        id as hris_team_id,
        hris_org_structure_id,
        parent_id,
        external_id,

        -- Strings
        name as hris_team_name,
        name_route as hris_team_name_route,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at
    -- Semi-structured data

    from {{ source('deel_public_stream', 'hris_teams_live') }}
    where "_meta/op" != 'd'
)

select *
from final
