-- stg_deel_ops_workbench__tasks_zendesk_tickets

{{
  config(
    materialized = 'view',
    schema = 'deel_ops_workbench',
    tags = ['hourly']
  )
}}

with final as (

    select
        id as unique_key,
        task_id,
        zendesk_ticket_id,

        is_following as is_following_zendesk_updates,

        created_at as record_created_at,
        updated_at as record_updated_at

    from {{ source('deel_ops_workbench', 'tasks_zendesk_tickets') }}
    where _fivetran_deleted = false

)

select *
from final
