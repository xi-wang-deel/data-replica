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
        time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        resolution_time_sla_target_seconds,
        processing_time_sla_target_seconds,

        -- Timestamps
        started_at,
        completed_at,

        -- Booleans
        is_resolution_time_sla_target_in_business_hours::boolean as is_resolution_time_sla_target_in_business_hours,
        is_processing_time_sla_target_in_business_hours::boolean as is_processing_time_sla_target_in_business_hours,
        is_resolution_time_sla_breached::boolean as is_resolution_time_sla_breached,
        is_processing_time_sla_breached::boolean as is_processing_time_sla_breached

    from unioned_tasks
)

select *
from final
