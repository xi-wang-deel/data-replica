-- stg_deel_ops_workbench__ops_workbench_tasks.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_ops_workbench',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as task_id,
        task_configuration_id,
        custom_task_status_id,
        assignee_id,
        source_id,
        created_by as created_by_user_id,

        -- Strings
        name,
        description,
        status,
        country,
        redirect_to_url,
        lower(origin) as task_origin,

        -- Numerics
        sla_time as sla_time_seconds_historic,
        high_priority,
        -- Booleans
        status in ('COMPLETED', 'CLOSED') as is_task_completed,
        -- Dates

        -- Timestamps
        created_at,
        due_at,
        updated_at,
        completed_at,
        sla_started_at,
        sla_paused_at,
        _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_ops_workbench', 'ops_workbench_tasks') }}
    where _fivetran_deleted = false
)

select *
from final
