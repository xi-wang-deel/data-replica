{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'api_zendesk',
    tags = ['zendesk_api_audits'],
    unique_key = 'audit_history_key',
    incremental_strategy='delete+insert',
    on_schema_change = 'append_new_columns'
) }}

select distinct
    audit_id,
    ticket_id,
    event_id,
    nullif(chat_id, '') as chat_id,
    nullif(message_id, '') as message_id,
    nullif(chat_index, '') as chat_index,
    nullif(parent_message_id, '') as parent_message_id,
    nullif(visitor_id, '') as visitor_id,
    nullif(replace(actor_id, 'agent:'), '') as actor_id,
    nullif(external_message_id, '') as external_message_id,
    nullif(support_attachment_id, '') as support_attachment_id,
    timestamp,
    nullif(actor_name, '') as actor_name,
    nullif(actor_type, '') as actor_type,
    nullif(event_type, '') as event_type,
    nullif(status_ts, '') as status_ts,
    nullif(reason, '') as reason,
    nullif(status, '') as status,
    nullif(type, '') as type,
    nullif(original_message_type, '') as original_message_type,
    nullif(message, '') as message,
    parse_json(replace(nullif(original_message, ''), 'None', 'null')) as original_message,
    nullif(is_history_context, '') as is_history_context,
    nullif(mime_type, '') as mime_type,
    strtok_to_array(regexp_replace(replace(nullif(tags, ''), '''', ''), '\\[|\\]', ''), ',') as tags,
    nullif(size, '') as size,
    nullif(options, '') as options,
    nullif(support_upload_token, '') as support_upload_token,
    nullif(message_source, '') as message_source,
    nullif(url, '') as url,
    nullif(filename, '') as filename,
    current_timestamp() as updated_at,
    {{ 
        dbt_utils.generate_surrogate_key(['audit_id', 'ticket_id', 'event_id', 'chat_index', 'timestamp', 'type', 'message', 'filename'])
    }} as audit_history_key
from
    {{ source('api', 'zd_ticket_audit_event_history') }}
where (try_to_number(actor_id) is not null and try_to_number(event_id) is not null) = true
