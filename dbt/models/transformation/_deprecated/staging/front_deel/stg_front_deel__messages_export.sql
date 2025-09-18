-- stg_front_deel__messages_export.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        unique_record_id as message_inbox_unique_id,
        nullif(message_api_id, '') as message_id,
        nullif(conversation_api_id, '') as conversation_id,
        nullif(inbox_api_id, '') as inbox_id,
        nullif(tag_api_ids, '') as tag_ids,
        nullif(message_id, '') as portal_message_id,
        nullif(conversation_id, '') as portal_conversation_id,
        {{ dbt_utils.generate_surrogate_key(['conversation_id', 'segment']) }} as conversation_segment_id,

        -- Strings
        nullif(lower(direction), '') as message_direction,
        nullif(status, '') as conversation_status,
        nullif(inbox, '') as inbox_name,
        nullif(attributed_to, '') as attributed_to_username,
        nullif(assignee, '') as assignee_username,
        nullif(author, '') as author_username,
        nullif(contact_name, '') as contact_name,
        nullif(contact_handle, '') as contact_email,
        nullif(account_names, '') as account_names,
        nullif("to", '') as message_recipient_emails,
        nullif(cc, '') as message_cc_emails,
        nullif(bcc, '') as message_bcc_emails,
        nullif(extract, '') as message_blurb,
        nullif(tags, '') as conversation_tag_names,
        nullif(subject, '') as conversation_subject,

        -- Numerics
        nullif(segment, '') as conversation_segment,
        nullif(reaction_time, '') as reaction_time_secs,
        nullif(total_reply_time, '') as total_reply_time_secs,
        nullif(handle_time, '') as handle_time_secs,
        nullif(response_time, '') as response_time_secs,

        -- Booleans
        to_boolean(autoreply) as is_autoreply,
        to_boolean(new_conversation) as is_new_conversation,
        to_boolean(first_response) as is_first_response,
        to_boolean(business_hours) as is_in_business_hours,
        to_boolean(segment_closed) as is_segment_closed,

        -- Dates

        -- Timestamps
        message_date as message_created_at,
        segment_start as segment_start_at,
        segment_end as segment_end_at,
        last_segment_activity as last_segment_event_at,
        snowflake_ingestion_timestamp

        -- Semi-structured data

    from {{ ref('front_messages') }}
)

select *
from final
