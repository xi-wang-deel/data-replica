-- fact_ops_job_requests.sql

{{
  config(
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'shared',
    tags = ['daily']
  )
}}

with roles_start as (
    select
        worker_id,
        job_title,
        effective_from as role_start_date
    from {{ ref('fact_deel_all_contracts') }}
),

base as (
    select
    -- Request identifiers
        cr.key,
        cr.summary,
        cr.job_title,
        hc.job_profile,

        -- Request classification
        case
            when cr.reason_for_role like '%Backfill%' then 'Backfill'
            when cr.reason_for_role like '%Additional%' then 'Net New'
            else 'Other'
        end as request_type,
        cr.status,

        -- Key stakeholders
        cr.hiring_manager,
        cr.department_head,

        -- Organizational structure
        hc.finance_department,
        hc.department,
        hc.residence_deel_region as region,
        hc.residence_country as country,
        hc.country_tier,

        -- Backfill details
        cr.backfill_type,
        coalesce(o.backfill_name, cr.team_member_full_name) as backfill_name,

        -- Timeline dates
        cr.created_at as request_created,
        cr.resolved_at as request_resolved,
        hc.worker_start_date,
        r.role_start_date,

        -- Timeline calculations
        datediff(day, cr.created_at, cr.resolved_at) as days_to_resolve,
        -- checks the difference of days between the creation of the request and any role the worker had
        -- because some workers get their roles changed after filling the req and they don't align anymore
        datediff(day, cr.created_at, coalesce(r.role_start_date, hc.worker_start_date)) as days_to_start,
        o.time_to_fill,

        -- Employee details
        hc.preferred_name,
        hc.worker_status,
        hc.manager_route,
        o.recruiter
    from {{ ref('im_combined_requests') }} as cr
        inner join {{ ref('dim_deel_employees_hris_cleaned') }} as hc
            on cr.key = hc.ats_request_number
        left join roles_start as r
            on hc.worker_id = r.worker_id
        left join {{ ref('int_ashby_openings') }} as o
            on cr.key = o.identifier
    where hc.manager_route like '%Carlos Santovena%'
    -- check if the days to start is positive, if so, get the MIN value
    -- if the days to start is negative it gets the MAX value, this is, the least negative number
    qualify
        coalesce(
            min(case when days_to_start >= 0 then days_to_start end) over (partition by cr.key),
            max(case when days_to_start < 0 then days_to_start end) over (partition by cr.key)
        )
        = days_to_start
    order by cr.created_at desc
)

select *
from
    base
qualify row_number() over (partition by key order by request_created desc) = 1
