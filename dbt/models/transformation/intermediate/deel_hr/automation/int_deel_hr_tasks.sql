-- int_deel_hr_tasks

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    unique_key = 'task_id',
    tags = ['deel_hr', 'daily']
) }}

with final as (
    select
        -- Primary Key
        tasks.task_id,

        -- IDs
        tasks.organization_id,
        tasks.creation_context_entity_id,
        tasks.task_type_id,
        tasks.hris_assignment_id,
        tasks.updated_by_hris_organization_user_id,
        tasks.created_by_hris_organization_user_id,
        tasks.resolved_by_hris_organization_user_id,

        -- Strings
        tasks.task_description,
        tasks.task_display_name,
        tasks.creation_context_entity_type,
        tasks.task_status,
        types.task_type_context,
        types.task_type_category,
        types.task_type_display_name,
        types.task_type_name,
        cta.label as task_cta_label,
        cta.route as task_cta_route,

        -- Numerics
        tasks.task_priority,

        -- Booleans
        tasks.is_reminder_sent,
        types.is_organization_admin,
        types.is_resolvable,
        types.use_internal_notifications,
        types.is_dismissable,
        coalesce(
            row_number() over (partition by tasks.organization_id order by tasks.created_at, tasks.task_id) = 1,
            false
        ) as is_first_organization_task,

        -- Dates

        -- Timestamps
        tasks.remind_at,
        tasks.created_at,
        tasks.resolved_at,
        tasks.updated_at,
        tasks.due_date,
        tasks.expired_at

    from {{ ref('stg_deel_public__tasks') }} as tasks
        left join {{ ref('stg_deel_public__task_call_to_actions') }} as cta
            on
                tasks.task_id = cta.task_id
        left join {{ ref('stg_deel_public__task_types') }} as types
            on
                tasks.task_type_id = types.task_type_id
)

select *
from final
