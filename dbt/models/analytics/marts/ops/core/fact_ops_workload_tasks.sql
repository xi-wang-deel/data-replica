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
        duration_hours,

        -- Timestamps
        started_at,
        completed_at

    from int_workload_tasks
)

select *
from final
