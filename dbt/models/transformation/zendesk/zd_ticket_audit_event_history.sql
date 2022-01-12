{{ config(
    materialized = "incremental",
    schema = "zendesk",
    tags = ["zendesk_api"],
    unique_key = "audit_history_key",
) }}

select distinct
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
    
    timestamp,
    actor_name,
    actor_type,
    event_type,
    status_ts,
    reason,
    status,
    type,
    original_message_type,
    message,
    parse_json(replace(original_message, 'None', 'null')) as original_message,
    is_history_context,
    mime_type,
    strtok_to_array(regexp_replace(replace(tags, '''', ''), '\\[|\\]', ''), ',') as tags,
    size,
    options,
    support_upload_token,
    message_source,
    url,
    filename,
    {{ dbt_utils.surrogate_key(['audit_id', 'ticket_id', 'event_id', 'chat_index', 'timestamp', 'type', 'message']) }} as audit_history_key
from  
    {{ source('api', 'zd_ticket_audit_event_history') }}