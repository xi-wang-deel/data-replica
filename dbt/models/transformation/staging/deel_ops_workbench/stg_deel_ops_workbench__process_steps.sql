-- stg_deel_ops_workbench__process_steps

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
        process_external_step_id,

        -- strings
        lower(step_type) as step_type,
        external_description,

        -- numerics
        step_number,
        (activation_delay / 3600)::int as activation_delay_hours,  -- can only take whole hours

        -- booleans
        show_on_organization_tracker as is_step_shown_on_organization_tracker,
        show_on_worker_tracker as is_step_shown_on_worker_tracker,

        -- timestamps
        flow_published_at::timestamp_tz as _fivetran_syncedat
        -- semi-structured data
    from {{ source('deel_ops_workbench_stream', 'process_steps') }}
    where "_meta/op" != 'd'
)

select *
from final
