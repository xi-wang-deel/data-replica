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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

    -- Semi-structured data

    from {{ source('deel_public_stream', 'hris_teams') }}
    where
        "_meta/op" != 'd'
)

select *
from final
