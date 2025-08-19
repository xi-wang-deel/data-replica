-- fact_ops_workbench_tasks.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops_workbench',
    tags = ['workbench_live']
) }}

with final as (
    select
        -- IDs
        task_id,
        source_id,
        task_configuration_id,
        assignee_id,
        assignee_user_id,
        team_id,
        requester_profile_id,
        created_by_user_id,
        process_step_id,
        process_id,

        -- Strings
        admin_link,
        name,
        description,
        source_type,
        task_type_name,
        status,
        custom_status,
        task_origin,
        assignee_email,
        created_by_user_email,
        country,
        country_name,
        redirect_to_url,
        team_name,
        creation_actor_type,
        conclusion_actor_type,

        -- Numerics
        time_in_escalated_minutes,
        time_on_hold_minutes,
        time_on_hold_after_in_progress_minutes,
        time_in_escalated_after_in_progress_minutes,
        time_paused_after_in_progress_minutes,
        sla_time_seconds,
        sla_time_seconds_historic,
        high_priority,
        time_to_last_reopened_seconds,
        number_of_sales_credits,

        -- Booleans
        is_breached_sla,
        is_close_to_breach_sla,
        is_reopened,
        is_jira_form_mirrored,
        is_task_config_archived,

        -- Dates

        -- Timestamps
        created_at,
        due_at,
        updated_at,
        completed_at,
        moved_in_progress_at,
        moved_to_do_at,
        assigned_at,
        escalated_at,
        on_hold_at,
        first_status_change_at,
        last_reopened_at,

        -- Semi-structured data
        custom_fields_details
    from {{ ref('int_ops_workbench_tasks') }}

)

select *
from final
