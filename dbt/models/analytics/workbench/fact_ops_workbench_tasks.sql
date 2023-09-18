-- fact_ops_workbench_tasks.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'workbench',
    tags = ['hourly']
) }}

with final as (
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

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        owt.created_at,
        max(iff(owtl.log_type = 'STATUS_CHANGED' and owtl.current_value = 'COMPLETED', owtl.created_at, null)) as completed_at,
        min(iff(owtl.log_type = 'STATUS_CHANGED' and owtl.current_value = 'IN_PROGRESS', owtl.created_at, null)) as moved_in_progress_at,
        min(iff(owtl.log_type = 'STATUS_CHANGED' and owtl.current_value = 'TO_DO', owtl.created_at, null)) as moved_to_do_at,
        min(iff(owtl.log_type = 'ASSIGNEE_CHANGED', owtl.created_at, null)) as assigned_at,
        min(iff(owtl.log_type = 'STATUS_CHANGED' and owtl.current_value = 'ESCALATED', owtl.created_at, null)) as escalated_at

        -- Semi-structured data
    from {{ ref('stg_deel_public__ops_workbench_tasks') }} owt
    left join {{ ref('stg_deel_public__ops_workbench_task_logs') }} owtl
        on owt.task_id = owtl.task_id
    where
        owt.created_at > '2023-09-05 12:30' --select tasks that were created after the introduction of ops_workbench_task_logs table
    group by 1,2,3,4,5,6,7,8,9
)

select *
from final