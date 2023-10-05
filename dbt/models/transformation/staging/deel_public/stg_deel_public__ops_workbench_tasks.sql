-- stg_deel_public__ops_workbench_tasks.sql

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
        id as task_id,
        public_id,
        assignee_id,
        source_id,

        -- Strings
        name,
        description,
        status,
        source_type,

        -- Numerics
        sla_time as sla_time_seconds,
        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        due_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_public', 'ops_workbench_tasks') }}
    where
        _fivetran_deleted = false
)

select *
from final