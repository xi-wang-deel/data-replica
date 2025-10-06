-- deel_hr_tasks

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'daily']
    )
}}

with final as (
    select
        -- Primary Key
        task_id,
        -- IDs
        organization_id,
        creation_context_entity_id,
        task_type_id,
        hris_assignment_id,
        updated_by_hris_organization_user_id,
        created_by_hris_organization_user_id,
        resolved_by_hris_organization_user_id,
        -- Strings
        task_description,
        task_display_name,
        creation_context_entity_type,
        task_status,
        task_type_context,
        task_type_category,
        task_type_display_name,
        task_type_name,
        task_cta_label,
        task_cta_route,
        -- Numerics
        task_priority,
        -- Booleans
        is_reminder_sent,
        is_organization_admin,
        is_resolvable,
        use_internal_notifications,
        is_dismissable,
        is_first_organization_task,
        -- Timestamps
        remind_at,
        created_at,
        resolved_at,
        updated_at,
        due_date,
        expired_at

    from {{ ref('int_deel_hr_tasks') }}
)

select *
from final
