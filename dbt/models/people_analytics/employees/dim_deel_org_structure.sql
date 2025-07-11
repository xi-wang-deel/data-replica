-- dim_deel_org_structure.sql 

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people']
    )
}}

with
org_structure_base_route as ( -- The base of org structure, regarding departments and teams
    select
        hp.worker_id,
        hp.preferred_name,
        max(case when ht.hris_team_id = p.hris_team_id and org.org_structure_name = 'Org Department' then ht.hris_team_name end)
            as org_department,
        max(case when ht.hris_team_id = p.hris_team_id and org.org_structure_name = 'Finance Department' then ht.hris_team_name end)
            as finance_department,
        max(case when ht.hris_team_id = p.hris_team_id and org.org_structure_name = 'Division' then ht.hris_team_name end)
            as division,
        case when ht.hris_team_id = p.hris_team_id then ht.hris_team_name_route end as department_route_base

    from {{ ref('stg_deel_public__hris_teams') }} as ht
        inner join {{ ref('stg_deel_public__hris_org_structures') }} as org
            on ht.hris_org_structure_id = org.hris_org_structure_id
        left join {{ ref('stg_deel_public__hris_positions') }} as p
            on ht.hris_team_id = p.hris_team_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on p.hris_profile_id = hp.hris_profile_oid
        left join {{ ref('stg_deel_public__hris_teams') }} as parent_ht
            on ht.parent_id = parent_ht.hris_team_id
    where
        org.organization_id = 3536
        and hp.organization_id = 3536
        and p.hris_position_id is not null
        and (org.org_structure_name in ('Org Department', 'Finance Department', 'Division'))
        and p.is_supportive = false
    group by all
),

org_structure_base as (
    select
        worker_id,
        preferred_name,
        max(org_department) as org_department,
        max(finance_department) as finance_department,
        max(division) as division,
        max(case when trim(split_part(department_route_base, ' / ', -1)) = trim(org_department) then department_route_base end) as department_route,
        trim(split_part(department_route, ' / ', 1)) as department_top_level,
        {%- for i in range (2,6) %}
            trim(split_part(department_route, ' / ', {{ i }})) as department_tier_{{ i }} {%- if not loop.last %}, {%- endif %}
        {%- endfor %}
    from org_structure_base_route
    group by all
),

final as ( -- Get Org Chart fields from HRIS for Deelers
    select
        worker_id,
        preferred_name,
        {%- for i in range (2,6) %}
            department_tier_{{ i }},
        {%- endfor %}
        max(org_department) as department,
        max(finance_department) as finance_department,
        max(division) as division,
        max(case when org_department is not null then department_route end) as department_route,
        trim(max(case when org_department is not null then department_top_level end)) as department_top_level
    from org_structure_base
    group by all
)

select *
from final
