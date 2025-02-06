-- int_ashby_teams.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_recruiting',
    tags = ['people','ashby']
  )
}}

with deel_ashby_team_mapping as (
    select
        t.team_id,
        t.parent_team_id,
        t.team_name,
        pt.team_name as parent_team_name,
        coalesce(a.hc_planning_group, t.team_name) as hc_planning_group

    from {{ ref('stg_ashby_deel__teams')}} as t
        left join {{ ref('ashby_teams') }} as a
            on t.team_name = a.ashby_team
        left join {{ ref('stg_ashby_deel__teams')}} as pt
            on t.parent_team_id = pt.team_id

)

select * from deel_ashby_team_mapping
