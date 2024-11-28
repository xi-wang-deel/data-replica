--stg_outreach_user_team.sql

{{ config(
    materialized = 'table',
    schema = 'outreach_deel',
    tags = ['daily']
) }}

with outreach_user_team as (
    select
        {{ dbt_utils.generate_surrogate_key(['user_id', 'team_id']) }} as unique_key,
        user_id,
        team_id
    from {{ source('outreach', 'user_team') }}
)

select * from outreach_user_team
