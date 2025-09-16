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

managers_base as ( -- Temporary manager source
    select
        hp.worker_id,
        hp.preferred_name,
        manager_information.preferred_first_name as manager_first_name,
        manager_information.preferred_last_name as manager_last_name,
        manager_information.preferred_name as manager_preferred_name,
        manager_information.work_email as manager_work_email,
        manager_information.worker_id as manager_worker_id

    from {{ ref('stg_deel_public__hris_profiles') }} as hp
        left join {{ ref('stg_deel_public__hris_profile_static') }} as hps
            on hp.hris_profile_id = hps.hris_profile_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as manager_information
            on hps.direct_manager_id = manager_information.hris_profile_id
    where hp.organization_id = 3536
),

managers_multilayers as ( -- CTE to get information about the 1st manager all the way up to the CEO
    select
        m1.worker_id,
        m1.preferred_name,
        m1.manager_preferred_name,
        {%- for i in range(2,11) %}
            m{{ i }}.manager_preferred_name as manager_level_{{ i }},
        {%- endfor %}
        {%- for i in range(2,11) %}
            m{{ i }}.manager_work_email as manager_level_{{ i }}_email,
        {%- endfor %}

        concat(
            m1.manager_preferred_name
            {%- for i in range(2,11) %}
                , case when manager_level_{{ i }} is not null then concat(' / ', manager_level_{{ i }}) else '' end --noqa
            {%- endfor %}
        ) as manager_route,

        concat(
            m1.manager_work_email
            {%- for i in range(2,11) %}
                , case when manager_level_{{ i }}_email is not null then concat(' / ', manager_level_{{ i }}_email) else '' end --noqa
            {%- endfor %}
        ) as manager_email_route

    from
        managers_base as m1
        {%- for i in range(2,11) %}
            left join managers_base as m{{ i }}
                on m{{ i-1 }}.manager_worker_id = m{{ i }}.worker_id
        {%- endfor %}
),

final_structure as ( -- Get Org Chart fields from HRIS for Deelers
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
),

count_reports as (
    select
        worker_id,
        coalesce(direct_reports_count, 0) as count_direct_reports
    from
        {{ source('ddd_people', 'dim_workers_source') }}
    where organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
),

indirect_reports as (
    select
        dm.manager_worker_id,
        count(distinct dm.worker_id) as indirect_reports

    from {{ ref('dim_deel_managers') }} as dm
        inner join {{ source('ddd_people', 'dim_workers_source') }} as s
            on dm.worker_id = s.worker_id
    where
        s.worker_status = 'active' and dm.manager_level > 1 -- excluding direct reports
        and s.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
    group by all

),


final as (
    select
        fs.*,
        ct.count_direct_reports as span_of_control,
        coalesce(ir.indirect_reports, 0) as count_indirect_reports,
        (span_of_control + count_indirect_reports) as total_reports,
        concat(fs.preferred_name, ' / ', coalesce(mm.manager_route, '')) as manager_route_inclusive,
        mm.manager_route,
        mm.manager_email_route,
        case
            when fs.worker_id = 1 then 0 -- Alex do not have a manager route, and the distance of him to himself should be 0
            else regexp_count(mm.manager_email_route, '@') -- the number of @ at this field shows how many managers we have up to Alex
        end as organizational_depth
    from final_structure as fs
        left join managers_multilayers as mm
            on fs.worker_id = mm.worker_id
        left join count_reports as ct
            on fs.worker_id = ct.worker_id
        left join indirect_reports as ir
            on fs.worker_id = ir.manager_worker_id
)

select * from final
