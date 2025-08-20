-- fact_ashby_ops_openings.sql

{{
  config(
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'shared',
    tags = ['daily']
  )
}}

with requests as (
    select
        request_type,
        req_id,
        key as jira_key
    from {{ ref('im_combined_requests') }}
    qualify row_number() over (partition by req_id order by created_at desc) = 1
),

openings as (
    select
        -- Identifiers & Keys
        opening_id,
        job_id,
        team_id,
        identifier,
        worker_id,

        -- Core Opening Details
        description,
        opening_state,
        close_reason_text,
        priority,
        time_to_fill,
        is_backfill,
        opening_created_at,
        opening_updated_at,
        opened_at,
        closed_at,

        -- Team & Org Structure
        team_name,
        team_route,
        team_top_level,
        hc_planning_group,

        -- Job Classification & Standardization
        employment_type,
        employment_type_fte_ic,
        hc_type,
        prm_pim_family,

        -- Sales-Specific Dimensions
        sales_lead,

        -- Headcount & Approval Tracking
        target_hire_date,
        target_hire_month,
        custom_field_target_hire_date,

        -- Finance & Department Info
        finance_department,
        country_tier,
        prm_pim_country,

        -- People & Roles
        hired_worker,
        hired_worker_email,
        department_head,
        director,
        manager_preferred_name,
        manager_worker_id,


        -- Compensation
        compensation_range,

        -- Audit & Change Tracking
        change_date,

        -- Backfill
        backfill_name

    from {{ ref('int_ashby_openings') }}
    where team_top_level = 'COGS' and coalesce(is_job_confidential, false) = false and coalesce(is_archived, false) = false -- if is_job_confidential is null, it's because it's not confidential
),

final as (
    select
        o.*,
        r.request_type,
        r.jira_key
    from openings as o
        left join requests as r
            on trim(o.identifier) = trim(r.req_id)
)

select * from final
-- 
