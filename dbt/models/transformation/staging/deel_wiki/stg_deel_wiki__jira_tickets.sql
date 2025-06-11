-- stg_deel_wiki__jira_tickets.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    unique_key = 'maintenance_ticket_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as maintenance_ticket_id,
        page_id as page_id,

        -- Strings
        assignee_email as assignee_email,
        status as ticket_status,
        ticket_key as jira_issue_key,
        ticket_url as jira_issue_url,

        -- Dates
        created_at::date as ticket_created_date,
        try_to_date(due_date) as ticket_due_date,

        -- Timestamps
        created_at::timestamp_tz as ticket_created_at,
        updated_at::timestamp_tz as ticket_updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced, -- To be removed: This key was kept for downstream backward compatibility
        flow_published_at::timestamp_tz as _record_synced_at

    from {{ source('wikijs_deel_stream', 'jira_tickets') }}
    where
        "_meta/op" != 'd'
        and ticket_status not in ('Done') --used for testing in production, actual status being used is 'Resolved'
)

select *
from final
