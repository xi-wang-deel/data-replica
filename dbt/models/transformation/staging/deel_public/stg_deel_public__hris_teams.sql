-- stg_deel_public__hris_teams.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'hris_team_id',
    tags = ['hourly']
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
        updated_at,
        _fivetran_synced

    -- Semi-structured data

    from {{ source('deel_public', 'hris_teams') }}
    where
        _fivetran_deleted = false
)

select *
from final
