-- fact_ashby_ops_openings.sql

{{
  config(
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'shared',
    tags = ['daily']
  )
}}

with
ipo_tickets as (
    select
        ji.issue_key as jira_key,
        ji.created_at,
        trim(max(case when fh.field_name = 'Req ID' then fh.field_value_raw end)) as req_id,
        fh.issue_type as request_type,
        ji.customfield_18171_payroll_country_peop as country_peop,
        ji.customfield_18174_payroll_entity_peop as payroll_entity_peop
    from {{ ref('fact_jira_issues') }} as ji
        left join {{ ref('base_jira_deel__field_history') }} as fh
            on ji.issue_id = fh.issue_id
    where ji.project_key = 'IPO'
    group by all
    qualify row_number() over (partition by req_id order by ji.created_at desc) = 1 -- remove duplicated tickets with same REQ ID
),

offers as (
    select distinct
        opening_id,
        min(case when lower(interview_stage_type) = 'offer' then entered_stage_at end) over (partition by opening_id)::date as first_offer_date
    from {{ ref('int_ashby_applications_history') }}
    where opening_id is not null
),

openings as (
    select
        -- Identifiers & Keys
        opening_id,
        job_id,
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
        hc_type,
        prm_pim_family,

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
        hired_worker_start_date,
        department_head,
        manager_preferred_name,
        manager_worker_id,
        hiring_manager,

        -- Audit & Change Tracking
        change_date,

        -- Backfill
        backfill_name

    from {{ ref('int_ashby_openings') }}
    where team_top_level = 'COGS' and is_job_confidential = false and is_archived = false
),

final as (
    select
        o.*,
        it.request_type,
        it.jira_key,
        it.country_peop,
        it.payroll_entity_peop,
        offers.first_offer_date
    from openings as o
        left join ipo_tickets as it
            on trim(o.identifier) = trim(it.req_id)
        left join offers
            on o.opening_id = offers.opening_id
)

select * from final
