-- im_headcount
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}

with hris as (
    -- Core employee data from HRIS
    select
        ats_request_number,
        worker_id,
        preferred_name,
        work_email,
        department,
        department_route,
        department_head,
        manager_preferred_name,
        worker_status,
        worker_start_date,
        contract_start_date,
        job_title,
        job_profile,
        contract_type_main,
        finance_department as hris_finance_dept,
        contract_country,
        manager_route,
        department_top_level,
        department_tier_2,
        department_tier_3,
        termination_end_date,
        last_date_of_work
    from {{ ref('dim_deel_employees_hris_cleaned') }}
    where worker_status in ('active', 'terminated')
),

all_workers_for_backfill as (
    select
        preferred_name,
        worker_status,
        termination_end_date,
        last_date_of_work
    from {{ ref('dim_deel_employees_hris_cleaned') }}
),

openings as (
    -- Active job openings from ATS
    select
        opening_id,
        identifier,  -- ATS request number
        worker_id,
        opening_state,
        hired_worker,
        hired_worker_email,
        hiring_manager,
        hiring_manager_email,
        department_head,
        team_route,
        finance_department,
        description as job_title,
        hc_type,
        team_name,
        is_backfill,
        backfill_name,
        opening_created_at,
        opened_at,
        closed_at,
        target_start_date,
        time_to_fill,
        total_number_of_candidates,
        number_of_active_candidates,
        recruiter,
        sales_region as opening_sales_region,
        sales_segment as opening_sales_segment
    from {{ ref('int_ashby_openings') }}
    where
        opening_state not in ('Draft', 'Closed')
        and not is_archived
),

hc_requests as (
    -- Headcount requests from Jira
    select
        key,
        req_id,
        department_head as request_dept_head,
        hiring_manager as request_hiring_manager,
        manager_preferred_name as request_manager_name,
        finance_department,
        status as request_status,
        created_at as request_created_date,
        resolved_at as request_resolved_date,
        days_to_resolution,
        type_of_change_to_existing_approved_headcount as change_type,
        backfill_type,
        team_member_full_name as backfill_for,
        job_title as requested_job_title,
        reason_for_role,
        number_of_headcount_requested,
        linked_issues
    from {{ ref('im_combined_requests') }}
    where request_type = 'HCP'
),

-- ================================================================
-- MAIN QUERY - Join everything together with resolution logic
-- ================================================================
final as (
    select
        -- ============ OPENING CORE FIELDS ============
        o.opening_id,
        o.identifier,
        o.opening_state,

        -- ============ DEPARTMENT RESOLUTION CASCADE ============
        -- Try each method in priority order
        coalesce(
            hr_ats.department_route,           -- 1. Direct ATS match
            hr_hired.department_route,         -- 2. Hired worker email match
            hr_hiring_mgr.department_route,    -- 3. Hiring manager email match
            hr_dept_head.department_route      -- 4. Department head match
        ) as resolved_department_route,

        -- Track which resolution method worked
        case
            when hr_ats.department_route is not null then 'ATS Request Number'
            when hr_hired.department_route is not null then 'Hired Worker Email'
            when hr_hiring_mgr.department_route is not null then 'Hiring Manager Email'
            when hr_dept_head.department_route is not null then 'Department Head'
            else 'Unresolved'
        end as resolution_method,

        -- ============ OPENING DETAILS ============
        o.job_title,
        o.hc_type,
        o.team_name,
        o.finance_department as opening_finance_dept,
        o.opening_created_at,
        o.opened_at,
        o.closed_at,
        o.target_start_date,

        -- ============ BACKFILL VALIDATION ============
        o.is_backfill,
        o.backfill_name as opening_backfill_name,

        -- Backfill person lookup
        backfilled_person.preferred_name as backfilled_person_found,
        backfilled_person.worker_status as backfilled_person_status,
        backfilled_person.termination_end_date as backfilled_termination_date,
        backfilled_person.last_date_of_work as backfilled_last_work_date,

        -- Backfill validation logic
        case
            when o.hc_type != 'Backfill'
                then
                    'N/A'
            when o.hc_type = 'Backfill' and o.worker_id is null
                then
                    'Pending Fill'
            when o.hc_type = 'Backfill' and backfilled_person.preferred_name is null
                then
                    'Not Found'
            when o.hc_type = 'Backfill' and backfilled_person.worker_status in ('active', 'onboarding')
                then
                    'Still Active'
            when o.hc_type = 'Backfill' and backfilled_person.worker_status = 'terminated'
                then
                    'Backfill Terminated'
            else '' || coalesce(backfilled_person.worker_status, 'Unknown')
        end as backfill_validation,

        -- Check for timing issues
        case
            when
                o.is_backfill = 'true'
                and backfilled_person.last_date_of_work is not null
                and hr_ats.worker_start_date is not null
                and hr_ats.worker_start_date < backfilled_person.last_date_of_work
                then 'Overlap'
            when
                o.is_backfill = 'true'
                and backfilled_person.last_date_of_work is not null
                and hr_ats.worker_start_date is not null
                then 'No Overlap'
        end as date_overlap_check,

        -- ============ PEOPLE INVOLVED ============
        o.hiring_manager,
        o.hiring_manager_email,
        o.department_head,
        o.recruiter,
        o.hired_worker,
        o.hired_worker_email,

        -- ============ JIRA REQUEST DETAILS ============
        hc.key as jira_key,
        hc.request_status,
        hc.request_created_date,
        hc.request_resolved_date,
        hc.days_to_resolution as request_resolution_days,
        hc.change_type,
        hc.backfill_type as request_backfill_type,
        hc.backfill_for as request_backfill_for,
        hc.requested_job_title,
        hc.reason_for_role,
        hc.number_of_headcount_requested,

        -- ============ WORKER DETAILS (when matched) ============
        coalesce(hr_ats.worker_id, hr_hired.worker_id) as worker_id,
        coalesce(hr_ats.preferred_name, hr_hired.preferred_name) as worker_name,
        coalesce(hr_ats.worker_status, hr_hired.worker_status) as worker_status,
        coalesce(hr_ats.worker_start_date, hr_hired.worker_start_date) as worker_start_date,
        coalesce(hr_ats.job_title, hr_hired.job_title) as actual_job_title,
        coalesce(hr_ats.contract_country, hr_hired.contract_country) as worker_country,

        -- ============ RESOLVED DEPARTMENT HIERARCHY ============
        coalesce(
            hr_ats.department,
            hr_hired.department,
            hr_hiring_mgr.department,
            hr_dept_head.department
        ) as resolved_department,

        coalesce(
            hr_ats.department_top_level,
            hr_hired.department_top_level,
            hr_hiring_mgr.department_top_level,
            hr_dept_head.department_top_level
        ) as resolved_dept_top_level,

        coalesce(
            hr_ats.hris_finance_dept,
            hr_hired.hris_finance_dept,
            hr_hiring_mgr.hris_finance_dept,
            hr_dept_head.hris_finance_dept
        ) as resolved_finance_dept,

        -- Manager info
        coalesce(hr_ats.manager_preferred_name, hr_hired.manager_preferred_name) as worker_manager,
        coalesce(hr_ats.manager_route, hr_hired.manager_route) as worker_manager_route,

        -- ============ METRICS ============
        o.time_to_fill,
        o.total_number_of_candidates,
        o.number_of_active_candidates,

        -- Time-based calculations
        datediff('day', hc.request_created_date, o.closed_at) as request_to_close_days,
        datediff('day', o.closed_at, hr_ats.worker_start_date) as close_to_start_days,
        datediff('day', hc.request_created_date, hr_ats.worker_start_date) as total_time_to_start,
        datediff('day', o.target_start_date, hr_ats.worker_start_date) as target_vs_actual_start,

        -- ============ PIPELINE STATUS ============
        case
            when o.opening_state = 'Filled' and hr_ats.worker_id is not null
                then
                    'Complete'
            when o.opening_state = 'Filled' and hr_ats.worker_id is null
                then
                    'Filled - No HRIS'
            when o.opening_state = 'Open' and hc.request_status = 'Done'
                then
                    'Open - Approved'
            when o.opening_state = 'Open' and hc.request_status is null
                then
                    'Open - No Request'
            when o.opening_state = 'Open' and hc.request_status not in ('Done', 'Cancelled')
                then
                    'Open - Request Pending'
            else 'Other'
        end as pipeline_status

    from openings as o

    -- ============ RESOLUTION CASCADE JOINS ============
    -- Try to match via ATS request number (most reliable)
        left join hris as hr_ats
            on o.identifier = hr_ats.ats_request_number

        -- Try to match via hired worker email (good for filled positions)
        left join hris as hr_hired
            on
                o.hired_worker_email = hr_hired.work_email
                and o.hired_worker_email is not null

        -- Try to match via hiring manager email (useful for open positions)
        left join hris as hr_hiring_mgr
            on
                o.hiring_manager_email = hr_hiring_mgr.work_email
                and o.hiring_manager_email is not null

        -- Try to match via department head name (last resort)
        left join hris as hr_dept_head
            on
                o.department_head = hr_dept_head.preferred_name
                and o.department_head is not null

        -- ============ BACKFILL PERSON LOOKUP ============
        left join all_workers_for_backfill as backfilled_person
            on
                o.hc_type = 'Backfill'
                and lower(trim(o.backfill_name)) = lower(trim(backfilled_person.preferred_name))
        -- ============ JIRA REQUEST LINKAGE ============
        left join hc_requests as hc
            on o.identifier = hc.key
)

select *
from final
qualify count(*) over (partition by opening_id) < 2 -- removes homonyms or duplicate ats number openings
order by
    pipeline_status,
    resolution_method,
    opening_state
