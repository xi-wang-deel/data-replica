-- stg_front_deel__conversation.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front']
) }}

with final as (
    select
        -- IDs
        a.id as conversation_id,
        a.teammate_id,
        a.last_message_id,

        -- Strings
        a.recipient_handle as conversation_recipient,
        a.recipient_role as conversation_recipient_role,
        a.status as conversation_status,
        a.subject as conversation_subject,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        a.created_at as conversation_created_at,
        a._fivetran_synced as fivetran_synced,
        a._fivetran_deleted as fivetran_deleted

        -- Semi-structured data

    from {{ source('front_deel', 'conversation') }} as a
)

select *
from final
where fivetran_deleted = false
