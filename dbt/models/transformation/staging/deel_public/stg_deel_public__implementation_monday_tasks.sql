-- stg_deel_public__implementation_monday_tasks.sql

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
        id as monday_task_id,
        implementation_board_monday_id,
        board_id,
        subitems_id,

        -- Strings
        initcap(lower(trim(label))) as subitems_label,
        status,
        description,
        owner,
        "group" as task_phase,

        --Booleans
        is_visible,

        -- Timestamps
        due_at::timestamp_tz as due_at,
        completed_at::timestamp_tz as completed_at,
        last_sync_at::timestamp_tz as last_sync_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'implementation_monday_tasks') }}
    where "_meta/op" != 'd'
)

select *
from final
