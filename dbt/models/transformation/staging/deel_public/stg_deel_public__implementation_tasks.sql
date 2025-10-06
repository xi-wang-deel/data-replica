-- stg_deel_public__implementation_tasks.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as implementation_task_id,
        legal_entity_id,
        implementation_step_id,
        completed_by as completed_by_user_id,

        -- Strings
        status,

        -- Timestamps
        due_at::timestamp_tz as due_at,
        completed_at::timestamp_tz as completed_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'implementation_tasks') }}
    where "_meta/op" != 'd'
)

select *
from final
