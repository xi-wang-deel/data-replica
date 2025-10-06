-- departments_snapshot.sql

{% snapshot departments_snapshot %}

{{ config(
    target_database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    target_schema = 'employees',
    unique_key = 'hris_profile_id',
    strategy = 'check',
    check_cols = 'all',
    tags = ['people']
) }}


    with org_structure_base_route as ( -- The base of org structure, regarding departments and teams
        select
            hp.hris_profile_id,
            hp.first_name,
            hp.last_name,
            max(case when ht.hris_team_id = p.hris_team_id and org.org_structure_name = 'Org Department' then ht.hris_team_name end)
                as org_department,
            max(case when ht.hris_team_id = p.hris_team_id and org.org_structure_name = 'Finance Department' then ht.hris_team_name end)
                as finance_department,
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
            and p.hris_position_id is not null
            and (org.org_structure_name = 'Org Department' or org.org_structure_name = 'Finance Department')
            and p.is_supportive = false
        group by all
    ),

    org_structure_base as (
        select
            hris_profile_id,
            first_name,
            last_name,
            max(org_department) as org_department,
            max(finance_department) as finance_department,
            max(case
                when trim(split_part(department_route_base, ' / ', -1)) = trim(org_department)
                    then department_route_base
            end) as department_route,
            trim(split_part(department_route, ' / ', 1)) as department_top_level,
            trim(split_part(department_route, ' / ', 2)) as department_tier_2,
            trim(split_part(department_route, ' / ', 3)) as department_tier_3,
            trim(split_part(department_route, ' / ', 4)) as department_tier_4,
            trim(split_part(department_route, ' / ', 5)) as department_tier_5,
            trim(split_part(department_route, ' / ', 6)) as department_tier_6,
            trim(split_part(department_route, ' / ', 7)) as department_tier_7,
            trim(split_part(department_route, ' / ', 8)) as department_tier_8,
            trim(split_part(department_route, ' / ', 9)) as department_tier_9
        from org_structure_base_route
        group by all
    ),

    org_structure as ( -- Get Org Chart fields from HRIS for Deelers
        select
            hris_profile_id,
            first_name,
            last_name,
            department_tier_2,
            department_tier_3,
            department_tier_4,
            department_tier_5,
            department_tier_6,
            department_tier_7,
            department_tier_8,
            department_tier_9,
            max(org_department) as org_department,
            max(finance_department) as finance_department,
            max(case when org_department is not null then department_route end) as department_route,
            trim(max(case when org_department is not null then department_top_level end)) as department_top_level
        from org_structure_base
        group by all
    ),

    final as ( -- Get Org Chart fields from HRIS for Deelers
        select
            hris_profile_id,
            {%- for i in range (2,10) %}
                department_tier_{{ i }},
            {%- endfor %}
            max(org_department) as department,
            max(finance_department) as finance_department,
            max(case when org_department is not null then department_route end) as department_route,
            max(case when org_department is not null then department_top_level end) as department_top_level
        from org_structure
        group by all
    )

    select * from final

{% endsnapshot %}
