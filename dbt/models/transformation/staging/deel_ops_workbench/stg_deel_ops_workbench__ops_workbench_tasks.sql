-- stg_deel_ops_workbench__ops_workbench_tasks.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_ops_workbench',
    tags = ['workbench_live']
  )
}}

with final as (
    select
        -- IDs
        id as task_id,
        task_configuration_id,
        custom_task_status_id,
        process_step_id,
        assignee_id,
        source_id,
        created_by as created_by_user_id,
        organization_id,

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
        created_at::timestamp_tz as created_at,
        due_at::timestamp_tz as due_at,
        updated_at::timestamp_tz as updated_at,
        completed_at::timestamp_tz as completed_at,
        sla_started_at::timestamp_tz as sla_started_at,
        sla_paused_at::timestamp_tz as sla_paused_at,
        flow_published_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_ops_workbench_stream', 'ops_workbench_tasks_live') }}
    where "_meta/op" != 'd'
)

select *
from final
