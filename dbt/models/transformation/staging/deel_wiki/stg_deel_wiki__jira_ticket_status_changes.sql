-- stg_deel_wiki__jira_ticket_status_changes.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    unique_key = 'maintenance_status_change_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as maintenance_status_change_id,
        ticket_id as maintenance_ticket_id,

        -- Strings
        author_email as author_email,
        status as ticket_status,

        -- Timestamps
        created_at::timestamp_tz as status_change_created_at,
        lead(status_change_created_at) over (partition by maintenance_ticket_id order by status_change_created_at) as next_status_change_created_at,
        _fivetran_synced

    from {{ source('wiki_deel', 'jira_ticket_status_changes') }}
    where _fivetran_deleted = false
)

select *
from final
