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


    with org_structure_base as ( -- The base of org structure, regarding deparments and teams
        select
            hp.hris_profile_id,
            max(case when ht.hris_team_id = p.hris_team_id and org.org_structure_name = 'Org Department' then ht.hris_team_name end)
                as org_department,
            max(case when ht.hris_team_id = p.hris_team_id and org.org_structure_name = 'Finance Department' then ht.hris_team_name end)
                as finance_department,
            max(case when ht.hris_team_id = p.hris_team_id then ht.hris_team_name_route end) as department_route,
            trim(split_part(department_route, '/', 1)) as department_top_level,
        {%- for i in range (2,10) %}
            trim(split_part(department_route, '/', {{ i }})) as department_tier_{{ i }} {%- if not loop.last %}, {%- endif %}
        {%- endfor %}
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
        from org_structure_base
        group by all
    )

    select * from final

{% endsnapshot %}
