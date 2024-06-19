-- stg_deel_ops_workbench__process_steps.sql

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
        id as process_step_id,
        process_id,
        ops_workbench_task_id,
        process_external_step_id,
        -- strings
        external_description,
        step_type,
        -- numerics
        step_number,
        -- booleans
        -- dates
        -- timestamps
        _fivetran_synced
        -- semi-structured data
    from
        {{ source('deel_ops_workbench', 'process_steps') }}
    where _fivetran_deleted = false
)

select *
from final
