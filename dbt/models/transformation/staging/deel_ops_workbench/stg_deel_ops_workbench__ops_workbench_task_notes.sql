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
        created_at::timestamp_tz as task_note_created_at,
        updated_at::timestamp_tz as task_note_updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_ops_workbench_stream', 'ops_workbench_task_notes') }}
    where "_meta/op" != 'd'

)

select *
from final
