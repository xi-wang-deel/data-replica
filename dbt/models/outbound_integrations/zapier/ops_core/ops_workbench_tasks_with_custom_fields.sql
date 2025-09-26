-- ops_workbench_tasks_with_custom_fields.sql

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

fact_ops_workbench_custom_fields as (

    select *
    from {{ ref('fact_ops_workbench_custom_fields') }}

),

final as (

    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key([
            'tasks.task_id',
            'coalesce(cast(custom_fields.surrogate_primary_key as string), \'NO_CUSTOM_FIELD\')'
        ]) }} as ops_workbench_tasks_with_custom_fields_id,

        -- IDs
        tasks.task_id,
        tasks.process_id,
        tasks.source_id,

        -- Strings
        tasks.name,
        tasks.task_type_name,
        custom_fields.custom_field_name,
        custom_fields.custom_value,
        tasks.country,
        tasks.country_name,
        tasks.status,
        tasks.custom_status,
        tasks.assignee_email,
        tasks.admin_link,
        tasks.description,
        tasks.source_type,

        -- Numerics


        -- Booleans
        tasks.is_breached_sla,
        (tasks.assignee_id is not null) as is_task_assigned,

        -- Dates


        -- Timestamps
        tasks.created_at,
        tasks.completed_at,
        tasks.escalated_at,
        tasks.first_status_change_at,
        tasks.last_reopened_at,
        tasks.moved_in_progress_at,
        tasks.moved_to_do_at,
        tasks.on_hold_at,
        tasks.due_at,
        tasks.updated_at

        -- Semi-structured data


        -- Other


    from fact_ops_workbench_tasks as tasks
        left join fact_ops_workbench_custom_fields as custom_fields
            on tasks.task_id = custom_fields.task_id

)

select *
from final
