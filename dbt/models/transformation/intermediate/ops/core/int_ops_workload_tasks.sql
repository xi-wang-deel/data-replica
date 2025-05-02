-- int_ops_workload_tasks.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with int_admin_tasks as (
    select *
    from {{ ref('int_ops_workload_admin_tasks') }}
),

int_jira_tasks as (
    select *
    from {{ ref('int_ops_workload_jira_tasks') }}
),

int_zendesk_tasks as (
    select *
    from {{ ref('int_ops_workload_zendesk_tasks') }}
),

int_workbench_tasks as (
    select *
    from {{ ref('int_ops_workload_workbench_tasks') }}
),

unioned_tasks as (
    select *
    from int_admin_tasks

    union all
    select *
    from int_jira_tasks

    union all

    select *
    from int_zendesk_tasks

    union all

    select *
    from int_workbench_tasks
),

final as (
    select
        -- IDs
        unique_key,
        task_id,

        -- Strings
        task_id_type,
        tool,
        team,
        operational_unit,
        task_type,
        task_subtype,

        -- Numerics
        duration_hours,

        -- Timestamps
        started_at,
        completed_at

    from unioned_tasks
)

select *
from final
