-- stg_api_zendesk_support_deel__ticket_audit_event_history.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support'],
    unique_key = 'audit_key',
) }}

with final as (
    select distinct

        -- IDs
        audit_history_key,
        audit_id,
        ticket_id,
        event_id,
        chat_id,
        message_id,
        chat_index,
        parent_message_id,
        visitor_id,
        actor_id,
        external_message_id,
        support_attachment_id,

        -- Strings
        actor_name,
        actor_type,
        event_type,
        reason,
        status,
        type,
        original_message_type,
        message,
        mime_type,
        size,
        options,
        support_upload_token,
        message_source,
        url,
        filename,

        -- Numerics
        status_ts,

        -- Booleans
        is_history_context,

        -- Dates

        -- Timestamps
        timestamp,
        updated_at,

        -- Semi-structured data
        original_message,
        tags
    from
        {{ ref('zd_ticket_audit_event_history') }}

    -- qualify to filter out duplicated row where audit_history_key is 2d443f275cd76ef1a65cfbcf023ce803
    qualify row_number() over (partition by audit_history_key order by timestamp asc) = 1
)

select *
from final
