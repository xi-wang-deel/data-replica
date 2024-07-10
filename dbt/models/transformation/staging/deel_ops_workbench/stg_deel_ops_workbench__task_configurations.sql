-- stg_deel_ops_workbench__task_configurations.sql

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
        id as task_configuration_id,
        team_id,
        -- Strings
        source_type,

        -- Numerics
        sla as sla_time_seconds,
        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_ops_workbench', 'task_configurations') }}
    where _fivetran_deleted = false
)

select *
from final
