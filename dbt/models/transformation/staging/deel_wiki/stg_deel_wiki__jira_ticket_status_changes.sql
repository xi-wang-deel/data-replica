-- stg_deel_wiki__jira_ticket_status_changes.sql

{{
  config(
    materialized = 'table',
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
        flow_published_at::timestamp_tz as _fivetran_synced, -- To be removed: This key was kept for downstream backward compatibility
        flow_published_at::timestamp_tz as _record_synced_at

    from {{ source('wikijs_deel_stream', 'jira_ticket_status_changes') }}
    where "_meta/op" != 'd'
)

select *
from final
