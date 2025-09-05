-- int_ashby_openings.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_recruiting',
    tags = ['people','ashby']
  )
}}

with base as ( -- Linking each custom field to it's own column
    select *
    from {{ ref('int_ashby_openings_custom_fields') }}
),

last_openings_version as ( -- Gets only the last version of the opening version jobs table
    select
        opening_version_id,
        job_id
    from {{ ref('stg_ashby_deel__opening_version_jobs') }}
    qualify row_number() over (partition by opening_version_id order by opening_version_jobs_updated_at desc) = 1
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

deelers_info as (
    select
        personal_email,
        worker_id,
        work_email,
        preferred_name,
        worker_status,
        worker_start_date,
        manager_preferred_name,
        manager_worker_id,
        ats_request_number
    from {{ ref('dim_deel_employees_hris_cleaned') }}
),

backfill_info as (
    select distinct
    -- same backfill names being used in multiple openings. This was reported to the TA team
        b.backfill_name,
        iff(di.worker_status != 'terminated', true, false) as is_backfill_active
    from base as b
        inner join deelers_info as di
            on lower(trim(b.backfill_name)) = lower(trim(di.preferred_name))
),

hired_candidates as ( -- The openings are 1:1 to headcount, so each opening can only have at max 1 hired candidate.
    select distinct
        oa.opening_id,
        coalesce(di.preferred_name, c.candidate_name) as hired_worker,
        di.worker_id,
        di.worker_start_date,
        di.work_email as hired_worker_email,
        di.manager_preferred_name,
        di.manager_worker_id

    from
        {{ ref('stg_ashby_deel__opening_applications') }} as oa
        inner join {{ ref('stg_ashby_deel__applications') }} as a
            on oa.application_id = a.application_id
        inner join {{ ref('int_ashby_candidates') }} as c
            on a.candidate_id = c.candidate_id
        inner join {{ ref('stg_ashby_deel__openings_version') }} as ov
            on oa.opening_id = ov.opening_id
        left join deelers_info as di
            on
                case
                    when concat(c.candidate_email_address, di.personal_email) is not null then c.candidate_email_address = di.personal_email
                    when concat(ov.identifier, di.ats_request_number) is not null then ov.identifier = di.ats_request_number
                    else trim(lower(c.candidate_name)) = trim(lower(di.preferred_name))
                end
    where a.application_status = 'hired'
),

openings as ( -- Brings information about the openings, the jobs a worker can apply to
    select
        o.opening_id,
        o.author_id,
        ov.team_id,
        t.team_name,
        ovj.job_id,
        ov.identifier,
        hc.hired_worker,
        hc.worker_id,
        hc.hired_worker_email,
        hc.worker_start_date as hired_worker_start_date,
        hc.manager_preferred_name,
        hc.manager_worker_id,
        ov.opening_version_description as description,
        cjr.reason_text as close_reason_text,
        o.opening_state,
        ov.employment_type,
        ov.target_hire_date,
        ov.target_start_date,
        o.opening_created_at,
        o.opening_updated_at,
        o.opened_at,
        o.closed_at,
        o.archived_at,
        o.is_archived
    from {{ ref('stg_ashby_deel__openings') }} as o
        left join {{ ref('stg_ashby_deel__close_job_reasons') }} as cjr
            on o.close_reason_id = cjr.close_job_reason_id
        left join {{ ref('stg_ashby_deel__openings_version') }} as ov
            on o.opening_id = ov.opening_id
        left join last_openings_version as ovj
            on ov.opening_version_id = ovj.opening_version_id
        left join team_mapped as t
            on ov.team_id = t.team_id
        left join hired_candidates as hc
            on o.opening_id = hc.opening_id
    where ov.is_latest_version
),

ashby_users as ( -- Information about the Ashby Users (Deelers)
    select
        app_user_id,
        email,
        concat(first_name, ' ', last_name) as user_name,
        global_role as author_global_role
    from {{ ref('stg_ashby_deel__app_users') }}
),

job_user_id as ( -- Gets the name of the Deeler responsible for each role in the hiring process
    select
        jur.job_id,
        max(case when p.process_role_type_title = 'Hiring Manager' then au.user_name end) as hiring_manager,
        max(case when p.process_role_type_title = 'Hiring Manager' then au.email end) as hiring_manager_email,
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

applications as ( -- Each application has an opening linked to it. People apply for openings (this will be refactored, 
    -- as the openings in Deel are only linked to an application for offer or hired candidates)
    select
        o.opening_id,
        ah.is_job_confidential,
        ah.job_title,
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
        inner join openings as o
            on ah.opening_id = o.opening_id
    where ah.is_application_current_stage
    group by all
),

final as (
    select
        -- Identifiers & Keys
        b.opening_id,
        o.job_id,
        o.identifier,
        o.worker_id,

        -- Core Opening Details
        o.description,
        o.opening_state,
        o.close_reason_text,
        b.is_backfill,
        b.backfill_name,
        bf.is_backfill_active,
        b.priority,
        o.opening_created_at,
        o.opening_updated_at,
        o.opened_at,
        o.closed_at,
        coalesce(o.is_archived, false) as is_archived,
        coalesce(app.is_job_confidential, false) as is_job_confidential,
        datediff(day, o.opened_at, o.closed_at) as time_to_fill,

        -- Team & Org Structure
        o.team_name,
        tm.team_route,
        tm.team_top_level,
        tm.hc_planning_group,
        b.org,
        b.sub_team,

        -- Job Classification & Standardization
        app.job_title,
        b.standardized_job_title,
        b.hc_type,
        b.prm_pim_family,

        -- Sales-Specific Dimensions
        b.sales_product_line,
        b.sales_region,
        b.sales_sub_region,
        b.sales_segment,

        -- Headcount & Approval Tracking
        b.target_hire_month,
        o.target_hire_date,
        o.target_start_date,
        b.cf_target_start_date,
        b.custom_field_target_hire_date,
        app.number_of_hired_candidates,
        app.number_of_active_candidates,
        app.number_of_archived_candidates,
        app.number_of_lead_candidates,
        app.number_of_preinterviewscreen_candidates,
        app.number_of_offer_candidates,
        app.total_number_of_candidates,

        -- Finance & Department Info
        b.finance_department,
        b.country_tier,
        b.prm_pim_country,

        -- People & Roles
        o.hired_worker,
        o.hired_worker_email,
        o.hired_worker_start_date,
        au.user_name as author_name,
        au.author_global_role,
        b.department_head,
        b.director,
        b.cf_hiring_manager,
        jui.hiring_manager,
        jui.hiring_manager_email,
        jui.recruiter,
        jui.sourcer,
        jui.recruiting_coordinator,
        o.manager_preferred_name,
        o.manager_worker_id,

        -- Audit & Change Tracking
        b.change_history,
        b.change_date,
        iff(o.worker_id is not null, true, false) as was_found_in_hris

    from openings as o
        left join base as b
            on o.opening_id = b.opening_id
        left join ashby_users as au
            on o.author_id = au.app_user_id
        left join applications as app
            on o.opening_id = app.opening_id
        left join team_mapped as tm on o.team_id = tm.team_id
        left join job_user_id as jui
            on o.job_id = jui.job_id
        left join backfill_info as bf
            on b.backfill_name = bf.backfill_name
    qualify count(*) over (partition by o.opening_id) < 2 -- removes homonyms or duplicate ats number openings
)

select *
from final
where
    identifier != 'TEST-633' -- removes test opening 
    and opening_id is not null
