-- stg_deel_ops_workbench__custom_task_statuses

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
        id as custom_task_status_id,
        status_pack_id,

        -- strings
        trim(name) as custom_status,
        status_category as default_status,

        -- numerics
        status_order,
        -- booleans

        -- timestamps
        created_at as custom_task_status_created_at,
        updated_at as custom_task_status_updated_at,
        _fivetran_synced as fivetran_synced_at
        -- Semi-structured data
    from {{ source('deel_ops_workbench', 'custom_task_statuses') }}
    where _fivetran_deleted = false

)

select *
from final
