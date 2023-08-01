-- stg_api_zendesk_support_deel__ticket_audit.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support'],
    unique_key = 'audit_key',
) }}

with final as (
    select
        -- IDs
        audit_id,
        ticket_id,
        audit_key,
        author_id,

        -- Strings
        channel,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at

        -- Semi-structured data

    from {{ ref('zd_ticket_audit') }}
)

select *
from final
