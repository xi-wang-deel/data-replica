-- stg_deel_public__tasks

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as task_id,

        -- IDs
        organization_id,
        creation_context_entity_id,
        task_type_id,
        null::number as hris_assignment_id,

        -- Strings
        description as task_description,
        display_name as task_display_name,
        updated_by as updated_by_hris_organization_user_id,
        creation_context_entity_type,
        created_by as created_by_hris_organization_user_id,
        status as task_status,
        resolved_by as resolved_by_hris_organization_user_id,

        -- Numerics
        priority as task_priority,

        -- Booleans
        reminder_sent as is_reminder_sent,

        -- Dates

        -- Timestamps
        remind_at::timestamp_tz as remind_at,
        created_at::timestamp_tz as created_at,
        resolved_at::timestamp_tz as resolved_at,
        updated_at::timestamp_tz as updated_at,
        due_date::timestamp_tz as due_date,
        expired_at::timestamp_tz as expired_at,

        -- Semi-structured data
        data as additional_data

        -- Other

    from {{ source('deel_public_stream', 'tasks') }}
    where "_meta/op" != 'd'
)

select *
from final
