-- int_ops_workbench_tasks.sql

{{ config(
    materialized = 'table',
    unique_key = 'task_id',
    schema = 'connectivity',
    tags = ['hourly']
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

time_in_status_raw as (
    select
        task_id,
        current_value,
        previous_value,
        last_value(current_value) over (partition by task_id order by created_at) as latest_status,
        case
            when previous_value = 'ESCALATED' then datediff('minute', lag(created_at) over (partition by task_id order by created_at asc), created_at)
            when latest_status = 'ESCALATED' and current_value = 'ESCALATED' then datediff('minute', created_at, current_timestamp)
        end as time_in_escalated_minutes,
        case
            when previous_value = 'ON_HOLD' then datediff('minute', lag(created_at) over (partition by task_id order by created_at asc), created_at)
            when latest_status = 'ON_HOLD' and current_value = 'ON_HOLD' then datediff('minute', created_at, current_timestamp)
        end as time_on_hold_minutes
    from ops_workbench_task_logs
    where
        log_type = 'STATUS_CHANGED'
),

time_in_status as (
    select
        task_id,
        sum(time_in_escalated_minutes) as time_in_escalated_minutes,
        sum(time_on_hold_minutes) as time_on_hold_minutes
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

        -- Numerics
        status_time.time_in_escalated_minutes,
        status_time.time_on_hold_minutes,
        task_configs.sla_time_seconds,
        tasks.sla_time_seconds_historic,
        tasks.high_priority,
        datediff(second, reopened.last_closed_or_completed_at, reopened.last_reopened_at) as time_to_last_reopened_seconds,

        -- Dates

        -- Timestamps
        tasks.created_at,
        tasks.due_at,
        tasks.updated_at,
        tasks.completed_at,
        milestones.moved_in_progress_at,
        milestones.moved_to_do_at,
        milestones.assigned_at,
        milestones.escalated_at,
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
    where
        tasks.created_at > '2023-09-05 12:30' --select tasks that were created after the introduction of ops_workbench_task_logs table --noqa
)

select *
from final
