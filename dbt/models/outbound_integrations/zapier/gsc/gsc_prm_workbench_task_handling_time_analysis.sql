-- gsc_prm_workbench_task_handling_time_analysis.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with fact_ops_workbench_tasks as (

    select *
    from {{ ref('fact_ops_workbench_tasks') }}

),

final as (

    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['tasks.task_type_name', 'tasks.assignee_email', 'date(tasks.completed_at)']) }} as gsc_prm_workbench_task_handling_time_analysis_id,

        -- IDs


        -- Strings
        tasks.task_type_name,
        tasks.assignee_email,

        -- Numerics
        avg(greatest(
            datediff('minute', tasks.moved_in_progress_at, tasks.completed_at)
            - coalesce(tasks.time_on_hold_after_in_progress_minutes, 0)
            - coalesce(tasks.time_in_escalated_after_in_progress_minutes, 0),
            0
        )) as avg_handling_time_from_in_progress_excluding_escalated_and_on_hold,

        -- Booleans


        -- Dates
        date(tasks.completed_at) as completed_date

        -- Timestamps


        -- Semi-structured data


        -- Other


    from fact_ops_workbench_tasks as tasks
    where
        tasks.team_name = 'GSC PRM team'
        and (tasks.status <> 'CLOSED' or tasks.status is null)
        and tasks.task_type_name is not null
        and tasks.completed_at is not null
    group by all

)

select *
from final
