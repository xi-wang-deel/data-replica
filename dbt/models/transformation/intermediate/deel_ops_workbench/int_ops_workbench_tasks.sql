-- int_ops_workbench_tasks.sql

{{ config(
    materialized = 'table',
    unique_key = 'task_id',
    schema = 'deel_ops_workbench',
    tags = ['hourly']
) }}

with ops_workbench_task_logs as (
    select
        task_id,
        previous_value,
        current_value,
        log_type,
        created_at
    from {{ ref('stg_deel_ops_workbench__ops_workbench_task_logs') }}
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


final as (
    select
        -- IDs
        tasks.task_id,
        tasks.source_id,
        ops_users.user_id as assignee_user_id,
        regexp_substr(tasks.description, 'User ID: (\\d+)', 1, 1, 'e') as requester_profile_id,

        -- Strings
        'https://admin.deel.network/ops-workbench/' || tasks.task_id as admin_link,
        tasks.name,
        tasks.description,
        task_configs.source_type,
        tasks.status,
        user.email as assignee_email,

        -- Numerics
        status_time.time_in_escalated_minutes,
        status_time.time_on_hold_minutes,
        task_configs.sla_time_seconds,

        -- Dates

        -- Timestamps
        tasks.created_at,
        tasks.due_at,
        max(
            iff(
                task_logs.log_type = 'STATUS_CHANGED' and task_logs.current_value = 'COMPLETED', task_logs.created_at, null
            )
        ) as completed_at,
        min(
            iff(
                task_logs.log_type = 'STATUS_CHANGED' and task_logs.current_value = 'IN_PROGRESS', task_logs.created_at, null
            )
        ) as moved_in_progress_at,
        min(
            iff(
                task_logs.log_type = 'STATUS_CHANGED' and task_logs.current_value = 'TO_DO',
                task_logs.created_at, null
            )
        ) as moved_to_do_at,
        min(
            iff(
                task_logs.log_type = 'ASSIGNEE_CHANGED', task_logs.created_at, null
            )
        ) as assigned_at,
        min(
            iff(
                task_logs.log_type = 'STATUS_CHANGED' and task_logs.current_value = 'ESCALATED',
                task_logs.created_at, null
            )
        ) as escalated_at,
        min(
            iff(
                task_logs.log_type = 'STATUS_CHANGED', task_logs.created_at, null
            )
        ) as first_status_change_at,

        -- Booleans
        coalesce(completed_at, current_timestamp) > tasks.due_at as is_breached_sla

        -- Semi-structured data

    from
        {{ ref('stg_deel_ops_workbench__ops_workbench_tasks') }} as tasks
        left join
            ops_workbench_task_logs as task_logs
            on tasks.task_id = task_logs.task_id
        left join
            time_in_status as status_time
            on tasks.task_id = status_time.task_id
        left join
            {{ ref('stg_deel_ops_workbench__ops_users') }} as ops_users
            on tasks.assignee_id = ops_users.ops_users_id
        left join
            {{ ref('stg_deel_public__users') }} as user
            on ops_users.user_id = user.user_id
        left join
            {{ ref('stg_deel_ops_workbench__task_configurations') }} as task_configs
            on tasks.task_configuration_id = task_configs.task_configuration_id
    where
        tasks.created_at > '2023-09-05 12:30' --select tasks that were created after the introduction of ops_workbench_task_logs table --noqa
    {{ dbt_utils.group_by(n=15) }} --noqa
)

select *
from final
