-- stg_deel_ops_workbench__process_external_steps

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
        id as process_external_step_id,
        process_step_id,
        -- strings
        name,
        status,
        internal_description,
        step_actor_type,
        -- numerics
        -- booleans
        -- dates
        suggested_eta as eta_completion_at,
        -- timestamps
        completed_at,
        started_at,
        _fivetran_synced
        -- Semi-structured data
    from
        {{ source('deel_ops_workbench', 'process_external_steps') }}
    where _fivetran_deleted = false
)

select *
from final
