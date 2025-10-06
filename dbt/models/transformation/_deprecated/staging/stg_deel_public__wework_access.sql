-- stg_deel_public__wework_access.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly'],
    enabled = false
  )
}}

with final as (
    select

        -- IDs
        id as wework_id,
        jira_ticket_id,
        contract_id,

        -- Strings
        status,
        jira_ticket_key,
        jira_ticket_type,

        -- Numerics

        -- Booleans

        -- Timestamps
        created_at,
        updated_at,
        cancelled_at,
        cancellation_scheduled_at,
        activated_at,
        _fivetran_deleted,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public', 'wework_accesses') }}
    where not _fivetran_deleted
)

select *
from final
