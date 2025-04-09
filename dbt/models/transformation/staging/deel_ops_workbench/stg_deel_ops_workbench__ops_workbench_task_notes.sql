-- stg_deel_ops_workbench__ops_workbench_task_notes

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
        id as task_note_id,
        task_id,
        organization_id,
        created_by as created_by_user_id,

        -- Strings
        trim(message) as task_note,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at as task_note_created_at,
        updated_at as task_note_updated_at,
        _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_ops_workbench', 'ops_workbench_task_notes') }}
    where _fivetran_deleted = false

)

select *
from final
