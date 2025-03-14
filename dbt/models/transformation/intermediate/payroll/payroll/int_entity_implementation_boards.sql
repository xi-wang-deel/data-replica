-- int_entity_implementation_boards.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['boards.board_id', 'tasks.subitems_id']) }} as unique_key,
        boards.board_id,
        tasks.subitems_id as task_id,


        -- Strings
        boards.board_name,
        boards.board_status,
        boards.board_permissions,
        tasks.subitems_label as task_name,
        tasks.status as task_status,
        tasks.description as task_description,
        tasks.owner as task_owner,
        tasks.task_phase,

        --Numerics
        boards.items_count as board_items_count,
        boards.synced_by as board_synced_by,


        -- Booleans
        tasks.is_visible as is_task_visible_to_client,


        -- Dates
        boards.last_sync_at as board_last_sync_at,
        boards.created_at as board_created_at,
        boards.updated_at as board_updated_at,
        tasks.due_at as task_due_at,
        tasks.completed_at as task_completed_at,
        tasks.last_sync_at as task_last_sync_at,
        tasks.created_at as task_created_at,
        tasks.updated_at as task_updated_at



    from {{ ref('stg_deel_public__implementation_monday_boards') }} as boards
        left join {{ ref('stg_deel_public__implementation_monday_tasks') }} as tasks
            on tasks.board_id = boards.board_id
)

select *
from final
