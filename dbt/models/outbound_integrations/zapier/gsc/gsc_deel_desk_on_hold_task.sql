-- gsc_deel_desk_on_hold_task.sql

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
        -- IDs
        tasks.task_id,

        -- Strings
        tasks.task_type_name,
        tasks.team_name,
        tasks.name,
        tasks.assignee_email,
        tasks.country,
        tasks.created_by_user_email,
        tasks.status,
        tasks.custom_status,

        -- Timestamps
        tasks.due_at,
        tasks.on_hold_at

    from fact_ops_workbench_tasks as tasks
    where
        tasks.team_name = 'GSC - Deel Desk Team'
        and tasks.status = 'ON_HOLD'
)

select *
from final
