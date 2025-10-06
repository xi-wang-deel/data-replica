-- stg_ashby_deel__teams.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people','ashby']
  )
}}

with final as (
    select
        -- IDs
        team_id,
        parent_team_id,
        organization_id,
        imported_id,

        -- Strings
        trim(team_name) as team_name,
        label,
        path,

        -- Booleans
        is_archived,

        -- Timestamps
        team_created_at,
        team_updated_at

    from
        {{ source('shares', 'team') }}
)

select *
from final
