-- fact_ops_workbench_tasks.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'workbench',
    tags = ['hourly']
) }}

with time_in_status_raw as (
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
    from {{ ref('stg_deel_public__ops_workbench_task_logs') }}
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
        owt.task_id,
        owt.source_id,
        owt.assignee_id,

        -- Strings
        'https://admin.deel.network/ops-workbench/' || owt.public_id as admin_link,
        owt.name,
        owt.description,
        owt.source_type,
        owt.status,
        du.email as assignee_email,

        -- Numerics
        tis.time_in_escalated_minutes,
        tis.time_on_hold_minutes,
        owt.sla_time_seconds,

        -- Dates

        -- Timestamps
        owt.created_at,
        owt.due_at,
        max(iff(owtl.log_type = 'STATUS_CHANGED' and owtl.current_value = 'COMPLETED', owtl.created_at, null)) as completed_at,
        min(iff(owtl.log_type = 'STATUS_CHANGED' and owtl.current_value = 'IN_PROGRESS', owtl.created_at, null)) as moved_in_progress_at,
        min(iff(owtl.log_type = 'STATUS_CHANGED' and owtl.current_value = 'TO_DO', owtl.created_at, null)) as moved_to_do_at,
        min(iff(owtl.log_type = 'ASSIGNEE_CHANGED', owtl.created_at, null)) as assigned_at,
        min(iff(owtl.log_type = 'STATUS_CHANGED' and owtl.current_value = 'ESCALATED', owtl.created_at, null)) as escalated_at,

        -- Booleans
        coalesce(completed_at, current_timestamp) > owt.due_at as is_breached_sla

        -- Semi-structured data

    from {{ ref('stg_deel_public__ops_workbench_tasks') }} owt
    left join {{ ref('stg_deel_public__ops_workbench_task_logs') }} owtl
        on owt.task_id = owtl.task_id
    left join time_in_status tis
        on owt.task_id = tis.task_id
    left join {{ ref('dim_user') }} du
        on owt.assignee_id = du.user_id
    where
        owt.created_at > '2023-09-05 12:30' --select tasks that were created after the introduction of ops_workbench_task_logs table
    {{ dbt_utils.group_by(n=14) }}
)

select *
from final