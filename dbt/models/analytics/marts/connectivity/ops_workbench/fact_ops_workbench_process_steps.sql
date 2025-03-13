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
        task_id,
        assignee_id,
        assignee_user_id,

        process_template_name,
        process_name,
        process_status,
        process_url,
        process_internal_description,
        process_country,
        team_name,
        process_owner_email,
        step_type,
        assignee_email,
        task_url,
        task_status,
        task_description,

        step_number,
        activation_delay_hours,

        is_process_completed,
        is_process_sla_breached,
        is_task_completed,
        is_task_sla_breached,
        is_task_config_archived,

        process_started_at,
        process_estimated_due_at,
        process_completed_at,
        process_created_at,
        process_updated_at,
        task_created_at,
        task_updated_at,
        task_due_at,
        task_completed_at
    from {{ ref('int_ops_workbench_process_steps') }}

)

select *
from final
