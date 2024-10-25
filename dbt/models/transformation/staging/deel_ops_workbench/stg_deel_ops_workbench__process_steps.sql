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
        ops_workbench_task_id,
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
        _fivetran_synced as fivetran_synced_at
        -- semi-structured data
    from {{ source('deel_ops_workbench', 'process_steps') }}
    where _fivetran_deleted = false
)

select *
from final
