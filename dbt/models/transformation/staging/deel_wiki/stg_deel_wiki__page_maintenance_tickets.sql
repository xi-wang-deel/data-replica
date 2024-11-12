-- stg_deel_wiki__page_maintenance_tickets.sql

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
        _fivetran_synced

    from {{ source('wiki_deel', 'page_maintenance_tickets') }}
    where
        _fivetran_deleted = false
        and ticket_status not in ('Done') --used for testing in production, actual status being used is 'Resolved'
)

select *
from final
