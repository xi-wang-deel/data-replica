--stg_outreach_team.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

with outreach_team as (
    select
        t.id as team_id,
        t.name as team_name
    from {{ source('outreach', 'team') }} as t
)

select * from outreach_team
