-- int_ashby_openings.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_recruiting',
    tags = ['people','ashby']
  )
}}

with flattened_custom_fields as ( -- Base for the Custom fields, already filtered on the Opening Version type, and where they are still valid
    select
        ov.opening_id,
        f.key as custom_field_id,
        f.value::string as custom_field_value
    from {{ ref('stg_ashby_deel__openings_version') }} as ov,
        lateral flatten(input => parse_json(ov.custom_fields)) as f
    where ov.is_latest_version

),

value_select_options as ( -- CTE to get the values for the Value Select types in the Custom Fields table
    select
        cf.custom_field_id,
        cf.custom_field_title,
        cf.field_type,
        cf.configuration,
        v.value:value::string as option_value,
        v.value:label::string as option_label
    from {{ ref('stg_ashby_deel__custom_fields') }} as cf,
        lateral flatten(input => parse_json(cf.configuration):selectableValues) as v
    where
        cf.field_type = 'ValueSelect'
        and cf.object_type = 'opening_version'
        and cf.deactivated_at is null
),

formatted_custom_fields as ( -- Gets the direct value for the custom field or gets them using the ValueSelect options
    select
        fcf.opening_id,
        cf.custom_field_id,
        coalesce(cf.custom_field_title, vso.custom_field_title) as custom_field_title,
        case
            when cf.field_type = 'ValueSelect' then vso.option_label
            else fcf.custom_field_value
        end as custom_field_value
    from flattened_custom_fields as fcf
        left join {{ ref('stg_ashby_deel__custom_fields') }} as cf
            on fcf.custom_field_id = cf.custom_field_id
        left join value_select_options as vso
            on
                fcf.custom_field_id = vso.custom_field_id
                and fcf.custom_field_value = vso.option_value
),

expanded_table as ( -- CTE to expand the custom fields json and join it with the base table
    select
        o.opening_id,
        fcf.custom_field_id,
        fcf.custom_field_title,
        fcf.custom_field_value
    from {{ ref('stg_ashby_deel__openings') }} as o
        left join formatted_custom_fields as fcf
            on o.opening_id = fcf.opening_id
),

base as ( -- Linking each custom field to it's own column
    select
        opening_id,
        max(case when custom_field_title = 'PRM and PIM Job Family' then custom_field_value end) as prm_pim_family,
        max(case when custom_field_title = 'Change History + Notes' then custom_field_value end) as change_history,
        max(case when custom_field_title = 'Is Backfill?' then custom_field_value end) as is_backfill,
        max(case when custom_field_title = 'Target Hire Month' then custom_field_value end) as target_hire_month,
        max(case when custom_field_title = 'Finance Department' then custom_field_value end) as finance_department,
        max(case when custom_field_title = 'Sales - Product Line' then custom_field_value end) as sales_product_line,
        max(case when custom_field_title = 'Standardized Job Title' then custom_field_value end) as standardized_job_title,
        max(case when custom_field_title = 'Head of Department' then custom_field_value end) as department_head,
        max(case when custom_field_title = 'Sales Region' then custom_field_value end) as sales_region,
        max(case when custom_field_title = 'Sales - Sub Region' then custom_field_value end) as sales_sub_region,
        max(case when custom_field_title = 'Sales - Segment' then custom_field_value end) as sales_segment,
        max(case when trim(custom_field_title) = 'HC Type' then custom_field_value end) as hc_type,
        max(case when trim(custom_field_title) = 'Country Tier' then custom_field_value end) as country_tier,
        max(case when trim(custom_field_title) = 'Org' then custom_field_value end) as org,
        max(case when trim(custom_field_title) = 'Director' then custom_field_value end) as director,
        max(case when trim(custom_field_title) = 'Compensation Range' then custom_field_value end) as compensation_range,
        max(case when trim(custom_field_title) = 'Employment Type' then custom_field_value end) as employment_type,
        max(case when trim(custom_field_title) = 'Target Start Date' then custom_field_value end) as cf_target_start_date,
        max(case when trim(custom_field_title) = 'Sales - Sales Lead' then custom_field_value end) as sales_lead,
        max(case when trim(custom_field_title) = 'Entity' then custom_field_value end) as entity,
        max(case when trim(custom_field_title) = 'Target Hire Date' then custom_field_value end) as custom_field_target_hire_date,
        max(case when trim(custom_field_title) = 'Deel Job Profile' then custom_field_value end) as deel_job_profile,
        max(case when trim(custom_field_title) = 'Sales Job Profile' then custom_field_value end) as sales_job_profile,
        max(case when trim(custom_field_title) = 'Change Date' then custom_field_value end) as change_date,
        max(case when trim(custom_field_title) = 'Audit Test' then custom_field_value end) as audit_test,
        max(case when trim(custom_field_title) = 'Employment Type (FTE/IC)' then custom_field_value end) as employment_type_fte_ic,
        max(case when trim(custom_field_title) = 'Priority' then custom_field_value end) as priority,
        max(case when trim(custom_field_title) = 'Approved by' then custom_field_value end) as approved_by,
        max(case when trim(custom_field_title) = 'PRM / PIM Country' then custom_field_value end) as prm_pim_country,
        max(case when trim(custom_field_title) = 'Sub-team' then custom_field_value end) as sub_team,
        max(case when trim(custom_field_title) = 'Job Seniority Level' then custom_field_value end) as job_seniority_level,
        max(case when trim(custom_field_title) = 'Sales - Sales Team' then custom_field_value end) as sales_team,
        max(case when trim(custom_field_title) = 'Hiring Manager' then custom_field_value end) as cf_hiring_manager,
        max(case when custom_field_title = 'Backfill team member name' then custom_field_value end) as backfill_name


    from expanded_table
    group by all
),

last_openings_version as ( -- Gets only the last version of the opening version jobs table
    select * from {{ ref('stg_ashby_deel__opening_version_jobs') }}
    qualify row_number() over (partition by opening_version_id order by opening_version_jobs_updated_at desc) = 1
),

openings as ( -- Brings information about the openings, the jobs a worker can apply to
    select
        o.opening_id,
        oa.application_id,
        o.close_reason_id,
        o.author_id,
        ov.team_id,
        t.team_name,
        ovj.job_id,
        ov.identifier,
        ov.opening_version_description as description,
        cjr.reason_text as close_reason_text,
        o.opening_state,
        o.import_source,
        o.is_archived,
        ov.target_hire_date,
        ov.target_start_date,
        ov.is_latest_version,
        o.opening_created_at,
        o.opening_updated_at,
        o.opened_at,
        o.closed_at,
        o.archived_at
    from {{ ref('stg_ashby_deel__openings') }} as o
        left join {{ ref('stg_ashby_deel__close_job_reasons') }} as cjr
            on o.close_reason_id = cjr.close_job_reason_id
        left join {{ ref('stg_ashby_deel__openings_version') }} as ov
            on o.opening_id = ov.opening_id
        left join last_openings_version as ovj
            on ov.opening_version_id = ovj.opening_version_id
        left join {{ ref('int_ashby_teams') }} as t
            on ov.team_id = t.team_id
        left join {{ ref('stg_ashby_deel__opening_applications') }} as oa
            on o.opening_id = oa.opening_id
    where ov.is_latest_version
),

ashby_users as ( -- Information about the Ashby Users (Deelers)
    select
        app_user_id,
        concat(first_name, ' ', last_name) as user_name,
        global_role as author_global_role
    from {{ ref('stg_ashby_deel__app_users') }}
),

job_user_id as ( -- Gets the name of the Deeler responsible for each role in the hiring process
    select
        jur.job_id,
        max(case when p.process_role_type_title = 'Hiring Manager' then au.user_name end) as hiring_manager,
        max(case when p.process_role_type_title = 'Recruiter' then au.user_name end) as recruiter,
        max(case when p.process_role_type_title = 'Sourcer' then au.user_name end) as sourcer,
        max(case when p.process_role_type_title = 'Recruiting Coordinator' then au.user_name end) as recruiting_coordinator

    from {{ ref('stg_ashby_deel__job_user_roles') }} as jur
        left join {{ ref('stg_ashby_deel__process_role_types') }} as p
            on jur.process_role_type_id = p.process_role_type_id
        left join ashby_users as au
            on jur.user_id = au.app_user_id
    group by all
),

applications_base as ( -- Each application has a job linked to it. People apply for jobs
    select
        o.opening_id,
        count(distinct ah.candidate_id) as total_number_of_candidates,
        count(distinct case when lower(ah.interview_stage_type) = 'hired' then ah.candidate_id end) as number_of_hired_candidates,
        count(distinct case when lower(ah.interview_stage_type) = 'active' then ah.candidate_id end) as number_of_active_candidates,
        count(distinct case when lower(ah.interview_stage_type) = 'archived' then ah.candidate_id end) as number_of_archived_candidates,
        count(distinct case when lower(ah.interview_stage_type) = 'lead' then ah.candidate_id end) as number_of_lead_candidates,
        count(distinct case
            when lower(ah.interview_stage_type) = 'preinterviewscreen'
                then ah.candidate_id
        end) as number_of_preinterviewscreen_candidates,
        count(distinct case when lower(ah.interview_stage_type) = 'offer' then ah.candidate_id end) as number_of_offer_candidates
    from {{ ref('int_ashby_applications_history') }} as ah
        left join openings as o
            on ah.job_id = o.job_id
    where ah.is_application_current_stage
    group by all
),

applications as (
    select
        opening_id,
        sum(total_number_of_candidates) as total_number_of_candidates,
        sum(number_of_hired_candidates) as number_of_hired_candidates,
        sum(number_of_active_candidates) as number_of_active_candidates,
        sum(number_of_archived_candidates) as number_of_archived_candidates,
        sum(number_of_lead_candidates) as number_of_lead_candidates,
        sum(number_of_preinterviewscreen_candidates) as number_of_preinterviewscreen_candidates,
        sum(number_of_offer_candidates) as number_of_offer_candidates
    from applications_base
    group by all
),

candidates as (
    select
        a.application_id,
        cd.candidate_name,
        cd.candidate_email_address

    from {{ ref('stg_ashby_deel__applications') }} as a
        left join {{ ref ('int_ashby_candidates') }} as cd
            on a.candidate_id = cd.candidate_id
),

team_mapped as ( -- Maps the teams in Ashby to our HC Planning Group
    select
        team_id,
        team_name,
        team_route,
        team_top_level,
        hc_planning_group
    from {{ ref('int_ashby_teams') }}
),

final as (
    select
        b.opening_id,
        o.author_id,
        o.identifier,
        o.team_id,
        o.job_id,

        au.user_name as author_name,
        au.author_global_role,
        cd.candidate_name,
        cd.candidate_email_address,
        o.description,
        o.opening_state,
        o.close_reason_text,
        o.team_name,
        tm.team_route,
        tm.team_top_level,
        tm.hc_planning_group,
        b.prm_pim_family,
        b.change_history,
        b.is_backfill,
        b.target_hire_month,
        b.finance_department,
        b.sales_product_line,
        b.standardized_job_title,
        b.department_head,
        b.sales_region,
        b.sales_sub_region,
        b.sales_segment,
        b.hc_type,
        b.org,
        b.director,
        b.compensation_range,
        b.employment_type,
        b.cf_target_start_date,
        b.sales_lead,
        b.country_tier,
        b.entity,
        b.custom_field_target_hire_date,
        b.deel_job_profile,
        b.sales_job_profile,
        b.change_date,
        b.audit_test,
        b.employment_type_fte_ic,
        b.priority,
        b.approved_by,
        b.prm_pim_country,
        b.sub_team,
        b.job_seniority_level,
        b.sales_team,
        b.cf_hiring_manager,
        b.backfill_name,
        app.number_of_hired_candidates,
        app.number_of_active_candidates,
        app.number_of_archived_candidates,
        app.number_of_lead_candidates,
        app.number_of_preinterviewscreen_candidates,
        app.number_of_offer_candidates,
        app.total_number_of_candidates,
        datediff(day, o.opened_at, o.closed_at) as time_to_fill,

        o.is_latest_version,
        o.target_hire_date,
        o.target_start_date,
        o.opening_created_at,
        o.opening_updated_at,
        o.opened_at,
        o.closed_at,
        o.is_archived,

        jui.hiring_manager,
        jui.recruiter,
        jui.sourcer,
        jui.recruiting_coordinator

    from base as b
        left join openings as o
            on b.opening_id = o.opening_id
        left join ashby_users as au
            on o.author_id = au.app_user_id
        left join applications as app
            on o.opening_id = app.opening_id
        left join team_mapped as tm on o.team_id = tm.team_id
        left join candidates as cd
            on o.application_id = cd.application_id
        left join job_user_id as jui
            on o.job_id = jui.job_id

)

select * from final
where identifier != 'TEST-633' -- removes test opening 
