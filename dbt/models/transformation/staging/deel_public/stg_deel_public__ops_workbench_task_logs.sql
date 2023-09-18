-- stg_deel_public__ops_workbench_task_logs.sql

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
        id as log_id,
        task_id,
        actor_id,
        source_id,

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
    from {{ source('deel_public', 'ops_workbench_task_logs') }}
    where
        _fivetran_deleted = false
)

select *
from final