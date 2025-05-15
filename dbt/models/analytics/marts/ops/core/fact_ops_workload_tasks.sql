-- fact_ops_workload_tasks.sql

{{
  config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'view',
    schema = 'ops',
    tags = ['hourly']
  )
}}

with int_workload_tasks as (
    select *
    from {{ ref('int_ops_workload_tasks') }}
),

final as (
    select
        -- IDs
        task_id,
        unique_key,

        -- Strings
        task_id_type,
        tool,
        team,
        operational_unit,
        task_type,
        coalesce(task_subtype, task_type) as task_subtype,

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
        is_resolution_time_sla_target_in_business_hours,
        is_processing_time_sla_target_in_business_hours,
        is_resolution_time_sla_breached,
        is_processing_time_sla_breached

    from int_workload_tasks
)

select *
from final
