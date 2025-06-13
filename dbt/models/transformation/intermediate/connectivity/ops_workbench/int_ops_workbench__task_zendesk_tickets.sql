-- int_ops_workbench__task_zendesk_tickets

{{ config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['hourly']
) }}

with task_zendesk_tickets as (

    select *
    from {{ ref('stg_deel_ops_workbench__tasks_zendesk_tickets') }}

),

zendesk_tickets as (

    select *
    from {{ ref('stg_deel_ops_workbench__zendesk_tickets') }}

),

final as (

    select
        task_zendesk_tickets.unique_key,
        task_zendesk_tickets.task_id,
        task_zendesk_tickets.zendesk_ticket_id,
        zendesk_tickets.external_zendesk_ticket_id,
        zendesk_tickets.requester_id,
        zendesk_tickets.submitter_id,
        zendesk_tickets.assignee_id,

        zendesk_tickets.zendesk_ticket_status,
        zendesk_tickets.zendesk_ticket_priority,
        zendesk_tickets.zendesk_ticket_subject,
        zendesk_tickets.zendesk_ticket_description,
        zendesk_tickets.sync_status,

        zendesk_tickets.comment_count,

        task_zendesk_tickets.is_following_zendesk_updates,

        -- Timestamps
        task_zendesk_tickets.record_created_at,
        zendesk_tickets.zendesk_ticket_created_at,
        zendesk_tickets.zendesk_ticket_updated_at

    from task_zendesk_tickets
        inner join zendesk_tickets
            on task_zendesk_tickets.zendesk_ticket_id = zendesk_tickets.zendesk_ticket_id

)

select *
from final
