-- stg_deel_ops_workbench__ops_workbench_task_logs.sql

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
        created_at,
        _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_ops_workbench', 'ops_workbench_task_logs') }}
    where _fivetran_deleted = false
)

select *
from final
