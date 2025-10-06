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
        completed_at::timestamp_tz as completed_at,
        started_at::timestamp_tz as started_at,
        flow_published_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data
    from
        {{ source('deel_ops_workbench_stream', 'process_external_steps') }}
    where "_meta/op" != 'd'
)

select *
from final
