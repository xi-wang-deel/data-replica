-- stg_deel_ops_workbench__custom_task_statuses_live.sql

    {{
      config(
        materialized = 'view',
        schema = 'deel_ops_workbench',
        tags = ['workbench_live']
      )
    }}

with final as (

    select
        -- IDs
        id as custom_task_status_id,
        status_pack_id,

        -- strings
        trim(name) as custom_status,
        status_category as default_status,

        -- numerics
        status_order,
        -- booleans

        -- timestamps
        created_at::timestamp_tz as custom_task_status_created_at,
        updated_at::timestamp_tz as custom_task_status_updated_at,
        flow_published_at::timestamp_tz as fivetran_synced_at
        -- Semi-structured data
    from {{ source('deel_ops_workbench_stream', 'custom_task_statuses_live') }}
    where "_meta/op" != 'd'

)

select *
from final
