-- fact_ops_workbench_process_steps.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops_workbench',
    tags = ['hourly']
) }}

with final as (

    select
        process_step_id,
        process_id,
        ops_team_id,
        ops_owner_user_id,
        organization_id,
        worker_hris_profile_id,

        process_template_name,
        process_name,
        process_status,
        process_url,
        process_internal_description,
        process_country,
        team_name,
        process_owner_email,
        step_type,

        step_number,
        activation_delay_hours,

        is_process_completed,
        is_process_sla_breached,
        are_all_tasks_completed,
        tasks_count,
        sla_breached_tasks_count,
        completed_tasks_count,

        process_started_at,
        process_estimated_due_at,
        process_completed_at,
        process_created_at,
        process_updated_at,
        first_task_created_at,
        first_task_due_at,
        first_task_completed_at
    from {{ ref('int_ops_workbench_process_steps') }}

)

select *
from final
