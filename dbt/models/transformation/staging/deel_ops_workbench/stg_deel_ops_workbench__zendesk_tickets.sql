-- stg_deel_ops_workbench__zendesk_tickets.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_ops_workbench',
    tags = ['hourly']
  )
}}

with final as (

    select
        id as zendesk_ticket_id,
        external_zendesk_ticket_id,
        requester_id,
        submitter_id,
        assignee_id,

        lower(status) as zendesk_ticket_status,
        lower(priority) as zendesk_ticket_priority,
        subject as zendesk_ticket_subject,
        description as zendesk_ticket_description,
        lower(sync_status) as sync_status,

        comment_count,

        zendesk_created_at::timestamp_tz as zendesk_ticket_created_at,
        zendesk_updated_at::timestamp_tz as zendesk_ticket_updated_at,
        created_at::timestamp_tz as record_created_at,
        updated_at::timestamp_tz as record_updated_at

    from {{ source('deel_ops_workbench_stream', 'zendesk_tickets') }}
    where "_meta/op" != 'd'

)

select *
from final
where zendesk_ticket_id not in (
    '0000c01e-f351-42e5-a3f2-23cb1287133d',
    '0003e18d-b513-43b6-ae2b-99d3ce331a26'
)
