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

schedule_source_types as (
    select *
    from {{ ref('int_workbench_deel__gsc_workbench_schedule_source_types') }}
),

employees as (
    select *
    from {{ ref('dim_deelers_information') }}
),

workbench_tasks as (
    select *
    from {{ ref('fact_ops_workbench_tasks') }}
),

-- Create comprehensive schedule-source mapping with valid date ranges
-- This combines schedule details with their associated source types and validity periods
schedule_source_mapping as (
    select
        sc.*,
        sst.workbench_source_type,
        sst.source_type_valid_from,
        sst.source_type_valid_to
    from schedules as sc
        inner join schedule_source_types as sst
            on sc.gsc_workbench_schedule_id = sst.gsc_workbench_schedule_id
),

-- Step 2: Identify which source types are covered by ANY schedule with their earliest valid dates
-- This filters out tasks that occurred before the source type was ever configured for any schedule
valid_source_types as (
    select 
        lower(sst.workbench_source_type) as valid_source_type,
        sst.schedule_name,
        min(sst.source_type_valid_from) as earliest_source_type_valid_from  -- Earliest date this source type was valid
    from schedule_source_types as sst
    group by all
),

-- Step 3: Match tasks to schedules with coverage gap analysis
-- 
-- BUSINESS LOGIC:
-- We want to analyze all tasks that SHOULD be covered by schedules (source type exists in schedules)
-- but also identify which ones fell through time gaps (outside scheduled windows)
-- 
-- IMPORTANT: We exclude tasks that occurred before any schedule was configured for that source type
-- This prevents false negatives where historical tasks appear "uncovered" when no coverage existed yet
--
-- TWO-STEP JOIN STRATEGY:
-- 1. INNER JOIN with valid_source_types: Only include tasks whose source types are covered by schedules
--    AND only tasks that occurred after the source type was first configured
-- 2. LEFT JOIN with schedule_source_mapping: Try to match tasks to actual scheduled time windows
-- 
-- FINAL RESULTS:
-- ✅ Source type valid + time window match = Full record with actual agent details
-- ✅ Source type valid + NO time window match = Record with "Not Scheduled" agent
-- ❌ Source type not valid OR task before first config = Record excluded entirely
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

        -- Schedule Data with coverage gap handling
        -- When ssm.* is NULL (no time window match), we use defaults for agent fields
        -- but keep the schedule_name from valid_source_types to show which schedule should cover this task
        coalesce(ssm.gsc_workbench_schedule_id, 0) as gsc_workbench_schedule_id,
        coalesce(ssm.agent_name, 'Not Scheduled') as agent_name,
        coalesce(ssm.agent_email, 'not_scheduled') as agent_email,
        vst.schedule_name,  -- Always populated from valid_source_types (which schedule covers this source type)
        ssm.schedule_start_date,
        ssm.schedule_end_date,
        ssm.schedule_start_time,
        ssm.schedule_end_time,
        ssm.schedule_start_timestamp_utc,
        ssm.schedule_end_timestamp_utc,
        iff(ssm.gsc_workbench_schedule_id is not null, true, false) as has_schedule_config

    from workbench_tasks as wb
    -- FIRST: Filter to only tasks with source types that are covered by schedules
        -- This ensures we only analyze tasks that SHOULD have coverage
        -- AND exclude tasks that occurred before any schedule existed for this source type
        inner join valid_source_types as vst
            on lower(wb.source_type) = vst.valid_source_type
            and wb.due_at >= vst.earliest_source_type_valid_from  -- Only tasks after source type was first configured
        -- SECOND: Try to match to actual scheduled time windows
        -- LEFT JOIN means we keep tasks even if they fall outside time windows
        left join schedule_source_mapping as ssm
            on
                wb.due_at between ssm.schedule_start_timestamp_utc and ssm.schedule_end_timestamp_utc
                and lower(ssm.workbench_source_type) = lower(wb.source_type)
                -- Add source type validity date logic
                and wb.due_at >= ssm.source_type_valid_from
                and wb.due_at <= ssm.source_type_valid_to
    where wb.due_at is not null  -- Only include tasks with valid due dates for accurate analysis
),

-- Step 4: Find previous scheduled agents for tasks due within 1 hour of schedule start
-- This identifies which agent was scheduled in the previous shift for tasks that are due
-- very close to the start of a new shift (within 1 hour)
previous_agent_mapping as (
    select
        t.task_id,
        t.due_at,
        t.source_type,
        -- Find the most recent schedule that ended before this task's due time
        -- but within 1 hour of the task due time
        prev_ssm.gsc_workbench_schedule_id as previous_gsc_workbench_schedule_id,
        prev_ssm.agent_name as previous_agent_name,
        prev_ssm.agent_email as previous_agent_email,
        prev_ssm.schedule_name as previous_schedule_name,
        prev_ssm.schedule_end_timestamp_utc as previous_schedule_end_timestamp_utc,
        -- Calculate time difference between task due and previous schedule end
        datediff('minute', prev_ssm.schedule_end_timestamp_utc, t.due_at) as minutes_since_previous_schedule_end
    from tasks_matched as t
        -- Find previous schedules that ended before this task's due time
        left join schedule_source_mapping as prev_ssm
            on lower(prev_ssm.workbench_source_type) = lower(t.source_type)
            and prev_ssm.schedule_end_timestamp_utc < t.due_at
            and t.due_at >= prev_ssm.source_type_valid_from
            and t.due_at <= prev_ssm.source_type_valid_to
        -- Only consider schedules that ended within 1 hour of the task due time
        where prev_ssm.schedule_end_timestamp_utc >= dateadd('hour', -1, t.due_at)
    -- Get the most recent previous schedule (closest to task due time)
    qualify row_number() over (
        partition by t.task_id 
        order by prev_ssm.schedule_end_timestamp_utc desc
    ) = 1
),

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

-- Step 5: Enrich with previous agent details and new dimensions
tasks_with_previous_agents as (
    select
        ae.*,
        -- Previous agent details (only for tasks due within 1 hour of schedule start)
        case 
            when pam.task_id is not null then pam.previous_agent_name
            else 'Not Scheduled'
        end as previous_agent_name,
        case 
            when pam.task_id is not null then pam.previous_agent_email
            else 'not_scheduled'
        end as previous_agent_email,
        case 
            when pam.task_id is not null then pam.previous_schedule_name
            else null
        end as previous_schedule_name,
        pam.previous_gsc_workbench_schedule_id,
        pam.previous_schedule_end_timestamp_utc,
        pam.minutes_since_previous_schedule_end,
        
        -- Time difference between task due date and schedule start (in minutes)
        case 
            when ae.schedule_start_timestamp_utc is not null 
            then datediff('minute', ae.schedule_start_timestamp_utc, ae.due_at)
            else null
        end as minutes_from_schedule_start_to_due,
        
        -- Boolean flag: task due within 1 hour of schedule start
        case 
            when ae.schedule_start_timestamp_utc is not null 
            then datediff('minute', ae.schedule_start_timestamp_utc, ae.due_at) <= 60
            else false
        end as is_due_within_hour_of_schedule_start
        
    from agent_enriched as ae
        left join previous_agent_mapping as pam
            on ae.task_id = pam.task_id
),

final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(["gsc_workbench_schedule_id","task_id"]) }} as schedule_task_key,

        -- IDs
        gsc_workbench_schedule_id,
        previous_gsc_workbench_schedule_id,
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
        previous_agent_name,
        previous_agent_email,
        schedule_name,
        previous_schedule_name,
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
        minutes_from_schedule_start_to_due,
        minutes_since_previous_schedule_end,

        -- Booleans
        is_breached_sla,
        is_close_to_breach_sla,
        is_reopened,
        has_schedule_config,
        is_due_within_hour_of_schedule_start,

        -- Dates
        schedule_start_date,
        schedule_end_date,

        -- Timestamps
        schedule_start_timestamp_utc,
        schedule_end_timestamp_utc,
        previous_schedule_end_timestamp_utc,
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

    from tasks_with_previous_agents
)

select *
from final
