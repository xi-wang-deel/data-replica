-- stg_deel_ops_workbench__tasks_zendesk_tickets.sql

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

        created_at::timestamp_tz as record_created_at,
        updated_at::timestamp_tz as record_updated_at

    from {{ source('deel_ops_workbench_stream', 'tasks_zendesk_tickets') }}
    where "_meta/op" != 'd'

)

select *
from final
