--stg_outreach_user_team.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

with outreach_user_team as (
    select
        {{ dbt_utils.generate_surrogate_key(['user_id', 'team_id']) }} as unique_key,
        user_id,
        team_id
    from {{ source('outreach', 'user_team') }}
)

select * from outreach_user_team
