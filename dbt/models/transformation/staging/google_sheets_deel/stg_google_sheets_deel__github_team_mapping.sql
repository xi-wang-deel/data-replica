-- stg_google_sheets_deel__github_team_mapping.sql

{{ config(
    materialized = 'table',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with raw as (
    select * from {{ source('google_sheets_inhouse_ingestion', 'rnd_github_team_mapping') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['name', 'email', 'githubusername']) }} as unique_key,
        -- Strings
        name as user_name,
        email as user_email,
        githubusername as github_username,
        team as user_team,
        role as user_role
    from raw
    qualify row_number() over (
        partition by name, email, githubusername
        order by _row
    ) = 1 -- There are very few duplicates from the soruce with two different roles, so we keep the first one
)

select *
from final
