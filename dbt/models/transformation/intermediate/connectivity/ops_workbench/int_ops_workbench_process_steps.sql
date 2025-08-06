-- int_ops_workbench_process_steps.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['hourly']
) }}

with processes as (

    select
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

        is_process_completed,
        is_process_sla_breached,

        process_started_at,
        process_estimated_due_at,
        process_completed_at,
        process_created_at,
        process_updated_at

    from {{ ref('int_ops_workbench_process_templates') }}
    where is_template_used = true

),

steps as (

    select
        process_step_id,
        process_id,
        step_type,
        step_number,
        activation_delay_hours,
        is_step_shown_on_organization_tracker,
        is_step_shown_on_worker_tracker
    from {{ ref('stg_deel_ops_workbench__process_steps') }}

),

tasks as (

    select
        task_id,
        assignee_id,
        assignee_user_id,
        process_step_id,
        assignee_email,
        admin_link as task_url,
        description as task_description,
        lower(status) as task_status,
        is_task_completed,
        is_breached_sla as is_task_sla_breached,
        is_task_config_archived,
        created_at as task_created_at,
        updated_at as task_updated_at,
        due_at as task_due_at,
        completed_at as task_completed_at
    from {{ ref('int_ops_workbench_tasks') }}

),

ops_users as (

    select
        ops_users.ops_user_id,
        ops_users.user_id,
        users.email
    from {{ ref('stg_deel_ops_workbench__ops_users') }} as ops_users
        inner join {{ ref('stg_deel_public__users') }} as users
            on ops_users.user_id = users.user_id

),

final as (

    select
        steps.process_step_id,
        processes.process_id,
        processes.ops_team_id,
        processes.ops_owner_user_id,
        processes.organization_id,
        processes.worker_hris_profile_id,

        processes.process_template_name,
        processes.process_name,
        processes.process_status,
        processes.process_url,
        processes.process_internal_description,
        processes.process_country,
        processes.team_name,
        ops_users.email as process_owner_email,
        steps.step_type,

        steps.step_number,
        steps.activation_delay_hours,

        processes.is_process_completed,
        processes.is_process_sla_breached,
        booland_agg(tasks.is_task_completed) as are_all_tasks_completed,
        count(tasks.task_id) as tasks_count,
        count_if(tasks.is_task_sla_breached) as sla_breached_tasks_count,
        count_if(tasks.is_task_completed) as completed_tasks_count,

        processes.process_started_at,
        processes.process_estimated_due_at,
        processes.process_completed_at,
        processes.process_created_at,
        processes.process_updated_at,
        min(tasks.task_created_at) as first_task_created_at,
        min(tasks.task_due_at) as first_task_due_at,
        min(tasks.task_completed_at) as first_task_completed_at

    from processes
        inner join steps on processes.process_id = steps.process_id
        left join tasks on steps.process_step_id = tasks.process_step_id
        left join ops_users on processes.ops_owner_user_id = ops_users.ops_user_id

    group by all

)

select *
from final
