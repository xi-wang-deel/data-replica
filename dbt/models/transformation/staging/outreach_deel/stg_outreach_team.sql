--stg_outreach_team.sql

{{ config(
    materialized = 'table',
    schema = 'outreach_deel',
    tags = ['daily']
) }}

with outreach_team as (
    select
        t.id as team_id,
        t.name as team_name
    from {{ source('outreach', 'team') }} as t
)

select * from outreach_team
