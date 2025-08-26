-- int_ops_workbench_tasks.sql

{{ config(
    materialized = 'table',
    unique_key = 'task_id',
    schema = 'connectivity',
    tags = ['workbench_live']
) }}

with ops_workbench_task_logs as (
    select
        task_id,
        previous_value,
        current_value,
        log_type,
        actor_type,
        created_at,

        case when log_type = 'TASK_CREATED' then actor_type end as creation_actor_type,
        case
            when
                row_number() over (
                    partition by task_id
                    order by case
                        when current_value in ('COMPLETED', 'CLOSED') and log_type = 'STATUS_CHANGED'
                            then created_at
                    end desc
                ) = 1
                then actor_type
        end as conclusion_actor_type

    from {{ ref('stg_deel_ops_workbench__ops_workbench_task_logs') }}
),

task_milestones as (
    select
        task_id,
        min(iff(log_type = 'STATUS_CHANGED' and current_value = 'IN_PROGRESS', created_at, null)) as moved_in_progress_at,
        min(iff(log_type = 'STATUS_CHANGED' and current_value = 'TO_DO', created_at, null)) as moved_to_do_at,
        min(iff(log_type = 'ASSIGNEE_CHANGED', created_at, null)) as assigned_at,
        min(iff(log_type = 'STATUS_CHANGED' and current_value = 'ESCALATED', created_at, null)) as escalated_at,
        min(iff(log_type = 'STATUS_CHANGED' and current_value = 'ON_HOLD', created_at, null)) as on_hold_at,
        min(iff(log_type = 'STATUS_CHANGED', created_at, null)) as first_status_change_at,
        min(iff(log_type = 'STATUS_CHANGED' and current_value in ('CLOSED', 'COMPLETED'), created_at, null)) as first_closed_or_completed_at,
        max(
            iff(log_type = 'STATUS_CHANGED' and current_value in ('ESCALATED', 'IN_PROGRESS', 'ON_HOLD', 'TO_DO'), created_at, null)
        ) as most_recent_escalated_or_in_progress_or_on_hold_or_to_do_at
    from ops_workbench_task_logs
    group by 1
),

task_actors as (
    select
        task_id,
        max(creation_actor_type) as creation_actor_type,
        max(conclusion_actor_type) as conclusion_actor_type
    from ops_workbench_task_logs
    group by 1
),

reopened_tasks as (
    select
        tm.task_id,
        tm.most_recent_escalated_or_in_progress_or_on_hold_or_to_do_at as last_reopened_at,
        max(iff(tl.log_type = 'STATUS_CHANGED' and tl.current_value in ('CLOSED', 'COMPLETED'), tl.created_at, null)) as last_closed_or_completed_at
    from task_milestones as tm
        left join ops_workbench_task_logs as tl
            on
                tm.task_id = tl.task_id
                and tm.most_recent_escalated_or_in_progress_or_on_hold_or_to_do_at > tl.created_at
                and tl.log_type = 'STATUS_CHANGED'
    where tm.first_closed_or_completed_at < tm.most_recent_escalated_or_in_progress_or_on_hold_or_to_do_at
    group by all
),

custom_status_mapping as (  -- Map custom task statuses to status packs
    select
        statuses.custom_task_status_id,
        statuses.status_pack_id,
        packs.status_pack_name,
        statuses.custom_status,
        statuses.default_status
    from {{ ref('stg_deel_ops_workbench__custom_task_statuses') }} as statuses
        inner join {{ ref('stg_deel_ops_workbench__status_packs') }} as packs
            on statuses.status_pack_id = packs.status_pack_id
),

custom_status_packs as (  -- Map tasks to status packs
    select
        tasks.task_id,
        custom_status_mapping.status_pack_id,
        custom_status_mapping.status_pack_name
    from {{ ref('stg_deel_ops_workbench__ops_workbench_tasks') }} as tasks
        left join custom_status_mapping
            on tasks.custom_task_status_id = custom_status_mapping.custom_task_status_id
),

logs_with_mapped_statuses as ( -- Enrich logs with mapped default statuses
    select
        logs.task_id,
        logs.created_at,
        logs.log_type,
        custom_status_packs.status_pack_name,

        -- Raw status values from logs
        logs.previous_value as previous_status,
        logs.current_value as current_status,

        -- Combined status mappings, falling back to raw value if not mapped
        coalesce(prev_statuses.default_status, logs.previous_value) as combined_previous_status,
        coalesce(current_statuses.default_status, logs.current_value) as combined_current_status,

        -- helpers for calculating time in each status
        lag(logs.created_at) over (partition by logs.task_id order by logs.created_at) as previous_created_at,
        last_value(coalesce(current_statuses.default_status, logs.current_value)) over (
            partition by logs.task_id order by logs.created_at
        ) as latest_status,
        row_number() over (partition by logs.task_id order by logs.created_at desc) as row_rank

    from ops_workbench_task_logs as logs

        left join custom_status_packs
            on logs.task_id = custom_status_packs.task_id

        -- Map previous and current values to default statuses using status_pack_id
        left join custom_status_mapping as prev_statuses
            on
                logs.previous_value = prev_statuses.custom_status
                and custom_status_packs.status_pack_id = prev_statuses.status_pack_id

        left join custom_status_mapping as current_statuses
            on
                logs.current_value = current_statuses.custom_status
                and custom_status_packs.status_pack_id = current_statuses.status_pack_id

    where logs.log_type = 'STATUS_CHANGED'
),

time_in_status_raw as (  -- Compute time spent in each key status per log span
    select
        logs.task_id,
        logs.status_pack_name,
        logs.combined_previous_status,
        logs.combined_current_status,
        logs.latest_status,

        -- Escalation duration: status changes from ESCALATED or if still ESCALATED on the last row
        case
            when logs.combined_previous_status = 'ESCALATED' and logs.combined_current_status != 'ESCALATED'
                    then datediff('second', logs.previous_created_at, logs.created_at)
            when logs.combined_current_status = 'ESCALATED' and logs.latest_status = 'ESCALATED' and logs.row_rank = 1
                then datediff('second', logs.created_at, current_timestamp)
        end as time_in_escalated_seconds,

        -- On-hold duration: status changes from ON_HOLD or if still ON_HOLD on the last row
        case
            when logs.combined_previous_status = 'ON_HOLD' and logs.combined_current_status != 'ON_HOLD'
                then datediff('second', logs.previous_created_at, logs.created_at)
            when logs.combined_current_status = 'ON_HOLD' and logs.latest_status = 'ON_HOLD' and logs.row_rank = 1
                then datediff('second', logs.created_at, current_timestamp)
        end as time_on_hold_seconds,

        -- Escalation duration: in business seconds (excluding weekends)
        case
            when logs.combined_previous_status = 'ESCALATED' and logs.combined_current_status != 'ESCALATED'
                then {{ datediff_seconds_excluding_weekends('logs.previous_created_at', 'logs.created_at') }}
            when logs.combined_current_status = 'ESCALATED' and logs.latest_status = 'ESCALATED' and logs.row_rank = 1
                then {{ datediff_seconds_excluding_weekends('created_at', 'current_timestamp') }}
        end as time_in_escalated_business_seconds,

        -- On-hold duration: same logic for ON_HOLD (excluding weekends)
        case
            when logs.combined_previous_status = 'ON_HOLD' and logs.combined_current_status != 'ON_HOLD'
                then {{ datediff_seconds_excluding_weekends('logs.previous_created_at', 'logs.created_at') }}
            when logs.combined_current_status = 'ON_HOLD' and logs.latest_status = 'ON_HOLD' and logs.row_rank = 1
                then {{ datediff_seconds_excluding_weekends('created_at', 'current_timestamp') }}
        end as time_on_hold_business_seconds,

        -- On-hold duration (only after moved_in_progress_at)
        case
            when logs.combined_previous_status = 'ON_HOLD' and logs.combined_current_status != 'ON_HOLD'
                and logs.previous_created_at >= milestones.moved_in_progress_at
                    then datediff('second',
                           greatest(logs.previous_created_at, milestones.moved_in_progress_at),
                           logs.created_at)
            when combined_current_status = 'ON_HOLD' and latest_status = 'ON_HOLD' and row_rank = 1
                 and logs.created_at >= milestones.moved_in_progress_at
              then datediff('second', greatest(logs.created_at, milestones.moved_in_progress_at), current_timestamp)
        end as time_on_hold_after_in_progress_seconds,

        -- Escalated duration (only after moved_in_progress_at)
        case
            when logs.combined_previous_status = 'ESCALATED' and logs.combined_current_status != 'ESCALATED'
                and logs.previous_created_at >= milestones.moved_in_progress_at
                then datediff('second', greatest(logs.previous_created_at, milestones.moved_in_progress_at), logs.created_at)
                when logs.combined_current_status = 'ESCALATED'
                    and logs.latest_status = 'ESCALATED'
                    and logs.row_rank = 1
                    and logs.created_at >= milestones.moved_in_progress_at
                then datediff('second', greatest(logs.created_at, milestones.moved_in_progress_at), current_timestamp)
            end as time_in_escalated_after_in_progress_seconds

    from logs_with_mapped_statuses as logs
        left join task_milestones as milestones
            on logs.task_id = milestones.task_id
),

time_in_status as (
    select
        task_id,
        sum(time_in_escalated_seconds) as time_in_escalated_seconds,
        sum(time_on_hold_seconds) as time_on_hold_seconds,
        sum(time_in_escalated_business_seconds) as time_in_escalated_business_seconds,
        sum(time_on_hold_business_seconds) as time_on_hold_business_seconds,
        sum(time_on_hold_after_in_progress_seconds) as time_on_hold_after_in_progress_seconds,
        sum(time_in_escalated_after_in_progress_seconds) as time_in_escalated_after_in_progress_seconds
    from time_in_status_raw
    group by 1
),

ops_users as (
    select
        ops_users.ops_user_id,
        ops_users.user_id,
        users.email
    from {{ ref('stg_deel_ops_workbench__ops_users') }} as ops_users
        inner join {{ ref('stg_deel_public__users') }} as users
            on ops_users.user_id = users.user_id
),

custom_fields_deduped as (  -- dedup custom fields per task, prioritizing rows with task_configuration_id
    select *
    from {{ ref('int_ops_workbench_custom_fields') }}
    where task_id is not null
    qualify row_number() over (
        partition by task_id, custom_field_name
        order by case when task_configuration_id is not null then 1 else 2 end
    ) = 1
),

custom_fields_aggregated as (
    select
        task_id,
        object_agg(custom_field_name::variant, custom_value::variant) as custom_fields_details
    from custom_fields_deduped
    group by 1
),

task_credits as (  -- mysales credits per task
    select
        tasks.task_id,
        count(distinct mysales.credit_id) as number_of_credits
    from {{ ref('stg_deel_ops_workbench__ops_workbench_tasks') }} as tasks
    inner join {{ ref('stg_deel_public_stream__my_sales_ops_workbench_extras') }} as mysales
        on tasks.source_id = mysales.source_id
        and mysales.credit_id is not null
    group by 1
),

final as (
    select
        -- IDs
        tasks.task_id,
        tasks.source_id,
        tasks.task_configuration_id,
        tasks.assignee_id,
        task_configs.team_id,
        assignee_ops.user_id as assignee_user_id,
        regexp_substr(tasks.description, 'User ID: (\\d+)', 1, 1, 'e') as requester_profile_id,
        tasks.created_by_user_id,
        tasks.process_step_id,
        steps.process_id,

        -- Strings
        'https://admin.deel.network/ops-workbench/' || tasks.task_id as admin_link,
        tasks.name,
        tasks.description,
        task_configs.source_type,
        task_configs.task_type_name,
        tasks.status,
        custom_task_statuses.custom_status,
        tasks.task_origin,
        assignee_ops.email as assignee_email,
        creator_ops.email as created_by_user_email,
        tasks.country,
        countries.name as country_name,
        tasks.redirect_to_url,
        ops_teams.team_name,
        task_actors.creation_actor_type,
        task_actors.conclusion_actor_type,

        -- Booleans
        coalesce(tasks.completed_at, current_timestamp) > tasks.due_at as is_breached_sla,
        coalesce(tasks.completed_at, current_timestamp) between tasks.due_at - interval '2 days' and tasks.due_at as is_close_to_breach_sla,
        tasks.is_task_completed,
        reopened.task_id is not null as is_reopened,
        task_configs.is_task_config_archived,
        task_configs.is_jira_form_mirrored,
        false as is_sla_paused_by_escalated_status,
        false as is_sla_paused_by_on_hold_status,
        false as is_sla_paused_by_status_change,
        task_configs.is_sla_excluding_weekends as is_sla_in_business_hours,

        -- Numerics
        coalesce(status_time.time_in_escalated_seconds, 0) + coalesce(status_time.time_on_hold_seconds, 0) as time_paused_seconds,
        coalesce(status_time.time_in_escalated_business_seconds, 0) + coalesce(status_time.time_on_hold_business_seconds, 0) as time_paused_business_seconds,
        floor(status_time.time_in_escalated_seconds/60) as time_in_escalated_minutes,
        floor(status_time.time_on_hold_seconds/60) as time_on_hold_minutes,
        floor(coalesce(status_time.time_on_hold_after_in_progress_seconds, 0)/60) as time_on_hold_after_in_progress_minutes,
        floor(coalesce(status_time.time_in_escalated_after_in_progress_seconds, 0)/60) as time_in_escalated_after_in_progress_minutes,
        floor(coalesce(status_time.time_on_hold_after_in_progress_seconds, 0) + coalesce(status_time.time_in_escalated_after_in_progress_seconds, 0))/60 as time_paused_after_in_progress_minutes,
        
        task_configs.sla_time_seconds,
        tasks.sla_time_seconds_historic,
        tasks.high_priority,
        datediff(second, reopened.last_closed_or_completed_at, reopened.last_reopened_at) as time_to_last_reopened_seconds,
        coalesce(task_credits.number_of_credits, 0) as number_of_sales_credits,

        -- Dates

        -- Timestamps
        tasks.created_at,
        tasks.due_at,
        tasks.updated_at,
        iff(tasks.is_task_completed, tasks.completed_at, null) as completed_at,
        tasks.sla_started_at,
        tasks.sla_paused_at,
        milestones.moved_in_progress_at,
        milestones.moved_to_do_at,
        milestones.assigned_at,
        milestones.escalated_at,
        milestones.on_hold_at,
        milestones.first_status_change_at,
        reopened.last_reopened_at,

        -- Semi-structured data
        custom_fields_aggregated.custom_fields_details
    from
        {{ ref('stg_deel_ops_workbench__ops_workbench_tasks') }} as tasks
        left join task_milestones as milestones
            on tasks.task_id = milestones.task_id
        left join reopened_tasks as reopened
            on tasks.task_id = reopened.task_id
        left join time_in_status as status_time
            on tasks.task_id = status_time.task_id
        left join ops_users as assignee_ops
            on tasks.assignee_id = assignee_ops.ops_user_id
        left join ops_users as creator_ops
            on tasks.created_by_user_id = creator_ops.ops_user_id
        left join task_actors
            on tasks.task_id = task_actors.task_id
        left join {{ ref('stg_deel_ops_workbench__task_configurations') }} as task_configs
            on tasks.task_configuration_id = task_configs.task_configuration_id
        left join {{ ref('stg_deel_ops_workbench__ops_teams') }} as ops_teams
            on task_configs.team_id = ops_teams.ops_team_id
        left join {{ ref('stg_seeds_countries') }} as countries
            on tasks.country = countries.alpha_2
        left join custom_fields_aggregated
            on tasks.task_id = custom_fields_aggregated.task_id
        left join {{ ref('stg_deel_ops_workbench__custom_task_statuses') }} as custom_task_statuses
            on tasks.custom_task_status_id = custom_task_statuses.custom_task_status_id
        left join task_credits on tasks.task_id = task_credits.task_id
        left join {{ ref('stg_deel_ops_workbench__process_steps') }} as steps
            on tasks.process_step_id = steps.process_step_id
    where
        tasks.created_at > '2023-09-05 12:30' --select tasks that were created after the introduction of ops_workbench_task_logs table --noqa
)

select *
from final
