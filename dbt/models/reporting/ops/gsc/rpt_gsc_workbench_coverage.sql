-- rpt_gsc_workbench_coverage.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['daily']
) }}

with schedules as (
    select *
    from {{ ref('base_workbench_deel__ops_gsc_workbench_schedules') }}
),

employees as (
    select *
    from {{ ref('dim_deelers_information') }}
),

workbench_tasks as (
    select *
    from {{ ref('fact_ops_workbench_tasks') }}
),

-- Extract individual source types from JSON array for precise task matching
-- Each schedule can cover multiple Workbench source types (e.g., "Onboarding-Registration", "Onboarding-Verification")
-- This CTE flattens the JSON array into individual rows to enable granular joins with workbench tasks
schedule_sources as (
    select
        sc.schedule_name,
        lower(st.value::string) as workbench_source_type  -- Normalize to lowercase for consistent matching
    from schedules as sc
        cross join lateral flatten(input => sc.workbench_source_types) as st  -- Flatten JSON array to rows
    group by all
),

tasks_matched as (
    select
        -- Workbench Data
        wb.task_id,
        wb.task_configuration_id,
        wb.assignee_user_id,
        wb.process_step_id,
        wb.process_id,
        wb.admin_link,
        wb.name as task_name,
        wb.description as task_description,
        wb.source_type,
        wb.task_type_name,
        wb.status as task_status,
        wb.team_name,
        wb.country,
        wb.country_name,
        wb.creation_actor_type,
        wb.conclusion_actor_type,
        wb.sla_time_seconds,
        wb.sla_time_seconds_historic,
        wb.high_priority,
        wb.is_breached_sla,
        wb.is_close_to_breach_sla,
        wb.is_reopened,
        wb.is_task_config_archived,
        wb.created_at,
        wb.due_at,
        wb.completed_at,
        wb.moved_in_progress_at,
        wb.moved_to_do_at,
        wb.assigned_at,
        wb.escalated_at,
        wb.on_hold_at,
        wb.first_status_change_at,
        wb.last_reopened_at,

        --Schedules Data
        sc.gsc_workbench_schedule_id,
        sc.agent_name,
        sc.agent_email,
        sc.schedule_name,
        sc.schedule_start_date,
        sc.schedule_end_date,
        sc.schedule_start_time,
        sc.schedule_end_time,
        sc.schedule_start_timestamp_utc,
        sc.schedule_end_timestamp_utc
    from workbench_tasks as wb
        inner join schedules as sc
        -- Match tasks to schedules based on time windows
            -- Tasks are assigned to agents based on when they're due, not when they're created
            on wb.due_at between sc.schedule_start_timestamp_utc and sc.schedule_end_timestamp_utc
        inner join schedule_sources as ss
            on
                sc.schedule_name = ss.schedule_name
                -- Match workbench task source_type to the flattened schedule source types
                -- This ensures tasks are only assigned to agents covering the relevant source type
                and ss.workbench_source_type = lower(wb.source_type)
    where wb.due_at is not null  -- Only include tasks with valid due dates for accurate schedule assignment
),

-- Enrich agent data with organizational context from HRIS
-- Uses agent_email from schedule to join with employee dimension for manager, department, and Slack details
agent_enriched as (
    select
        t.*,
        e.deel_people_id,
        e.slack_user_id as agent_slack_user_id,
        e.manager_preferred_name,
        e.manager_work_email,
        e.department,
        e.department_top_level,
        e.manager_route as manager_hierarchy,
        e.group_name
    from tasks_matched as t
        left join employees as e
            on lower(t.agent_email) = lower(e.work_email)
),

final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(["gsc_workbench_schedule_id","task_id"]) }} as schedule_task_key,

        -- IDs
        gsc_workbench_schedule_id,
        task_id,
        task_configuration_id,
        assignee_user_id,
        process_step_id,
        process_id,
        deel_people_id,
        agent_slack_user_id,

        -- Strings
        agent_name,
        agent_email,
        schedule_name,
        manager_preferred_name as agent_manager_name,
        manager_work_email as agent_manager_email,
        department as agent_department,
        department_top_level as agent_department_top,
        manager_hierarchy,
        group_name as agent_group,
        source_type,
        task_name,
        task_description,
        task_type_name,
        task_status,
        team_name,
        country,
        country_name,
        admin_link,

        -- Numerics
        high_priority,
        sla_time_seconds,
        sla_time_seconds_historic,

        -- Booleans
        is_breached_sla,
        is_close_to_breach_sla,
        is_reopened,
        is_task_config_archived,

        -- Dates
        schedule_start_date,
        schedule_end_date,

        -- Timestamps
        schedule_start_timestamp_utc,
        schedule_end_timestamp_utc,
        created_at as task_created_at,
        due_at as task_due_at,
        completed_at as task_completed_at,
        moved_in_progress_at,
        moved_to_do_at,
        assigned_at,
        escalated_at,
        on_hold_at,
        first_status_change_at,
        last_reopened_at

        -- Semi-structured data

        -- Other

    from agent_enriched
)

select *
from final
