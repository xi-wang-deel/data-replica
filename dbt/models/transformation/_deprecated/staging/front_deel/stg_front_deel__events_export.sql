-- stg_front_deel__events_export.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        unique_record_id as event_inbox_unique_id,
        nullif(activity_api_id, '') as event_id,
        nullif(message_api_id, '') as message_id,
        nullif(inbox_api_id, '') as inbox_id,
        nullif(conversation_api_id, '') as conversation_id,
        nullif(tag_api_ids, '') as tag_ids,
        nullif(tag_api_ids_at_activity_time, '') as tag_ids_at_event_time,
        nullif(inbox_api_ids_at_activity_time, '') as inbox_ids_at_event_time,
        nullif(previous_inbox_ids, '') as previous_inbox_ids,
        nullif(comment_api_id, '') as comment_id,
        nullif(activity_id, '') as portal_event_id,
        nullif(message_id, '') as portal_message_id,
        nullif(conversation_id, '') as portal_conversation_id,
        {{ dbt_utils.generate_surrogate_key(['conversation_id', 'segment']) }} as conversation_segment_id,

        -- Strings
        nullif(type, '') as event_type,
        nullif(source, '') as event_source,
        nullif(lower(direction), '') as message_direction,
        nullif(status, '') as conversation_status,
        nullif(status_at_activity_time, '') as conversation_status_at_event_time,
        nullif(inbox_at_activity_time, '') as inbox_names_at_event_time,
        nullif(inbox, '') as inbox_name,
        nullif(attributed_to, '') as attributed_to_username,
        nullif(assignee, '') as assignee_username,
        nullif(author, '') as author_username,
        nullif(contact_name, '') as contact_names,
        nullif(contact_handle, '') as contact_emails,
        nullif(account_names, '') as account_names,
        nullif("to", '') as message_recipient_emails,
        nullif(cc, '') as message_cc_emails,
        nullif(bcc, '') as message_bcc_emails,
        nullif(extract, '') as message_blurb,
        nullif(tags, '') as conversation_tag_names,
        nullif(tags_at_activity_time, '') as conversation_tag_names_at_event_time,
        nullif(subject, '') as conversation_subject,

        -- Numerics
        nullif(segment, '') as conversation_segment,
        nullif(reaction_time, '') as reaction_time_secs,
        nullif(total_reply_time, '') as total_reply_time_secs,
        nullif(handle_time, '') as handle_time_secs,
        nullif(response_time, '') as response_time_secs,
        nullif(stage_resolution_time, '') as stage_resolution_time_secs,
        nullif(replies_to_resolution, '') as replies_to_resolution_secs,
        nullif(tag_application_duration, '') as tag_application_duration_secs,

        -- Booleans
        to_boolean(autoreply) as is_autoreply,
        to_boolean(new_conversation) as is_new_conversation,
        to_boolean(first_response) as is_first_response,
        to_boolean(business_hours) as is_in_business_hours,
        to_boolean(segment_closed) as is_segment_closed,
        to_boolean(segment_contains_messages) as segment_contains_messages,

        -- Dates

        -- Timestamps
        message_date as event_created_at,
        segment_start as segment_start_at,
        segment_end as segment_end_at,
        last_segment_activity as last_segment_event_at,
        snowflake_ingestion_timestamp

        -- Semi-structured data

    from {{ ref('front_events') }}
)

select *
from final
