-- stg_deel_ops_workbench__ops_workbench_task_logs_live.sql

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
        id as log_id,
        task_id,
        actor_id,

        -- Strings
        previous_value,
        current_value,
        log_type,
        actor_type,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        flow_published_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_ops_workbench_stream', 'ops_workbench_task_logs_live') }}
    where "_meta/op" != 'd'
)

select *
from final
