-- int_ashby_teams.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_recruiting',
    tags = ['people','ashby']
  )
}}

with recursive teamhierarchy as (
    -- base case: start with root teams (teams with no parent or null parent_team_id)
    select
        team_id,
        team_name,
        parent_team_id,
        array_construct(team_id) as id_path,
        array_construct(team_name) as name_path,
        1 as level
    from {{ ref('stg_ashby_deel__teams')}}
    where parent_team_id is null
    union all
    -- recursive case: join child teams with their parents
    select
        t.team_id,
        t.team_name,
        t.parent_team_id,
        array_append(th.id_path, t.team_id) as id_path,
        array_append(th.name_path, t.team_name) as name_path,
        th.level + 1 as level
    from {{ ref('stg_ashby_deel__teams')}} as t
        inner join teamhierarchy as th on t.parent_team_id = th.team_id
),

expanded_teams as (
-- final query to display the hierarchy with level columns
    select
        team_id,
        team_name,
        level as team_depth,
        -- extract team names at each level
        name_path[0]::varchar as level_1_team,
        name_path[1]::varchar as level_2_team,
        name_path[2]::varchar as level_3_team,
        name_path[3]::varchar as level_4_team,
        name_path[4]::varchar as level_5_team,
        name_path[5]::varchar as level_6_team,
        concat(
            level_1_team
            {%- for i in range(2,7) %}
                , case when level_{{ i }}_team is not null then concat(' / ', level_{{ i }}_team) else '' end --noqa
            {%- endfor %}
        ) as team_route

    from teamhierarchy
    order by level, name_path
),

deel_ashby_team_mapping as (
    select
        t.*,
        trim(split_part(t.team_route, '/', 1)) as team_top_level,
        coalesce(a.hc_planning_group, t.team_name) as hc_planning_group

    from expanded_teams as t
        left join {{ ref('stg_deel__ashby_teams') }} as a
            on t.team_name = a.ashby_team

)

select * from deel_ashby_team_mapping
