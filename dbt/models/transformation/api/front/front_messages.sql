-- front_messages.sql


{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'api_front',
    tags = ['api_front'],
    unique_key = 'unique_record_id',
    on_schema_change='sync_all_columns',
    full_refresh = false
) }}


select
    {{ dbt_utils.generate_surrogate_key(['message_api_id', 'inbox_api_id']) }} as unique_record_id,
    message_id,
    conversation_id,
    segment,
    direction,
    status,
    inbox,
    inbox_api_id,
    message_date,
    autoreply,
    reaction_time,
    total_reply_time,
    handle_time,
    response_time,
    attributed_to,
    assignee,
    author,
    contact_name,
    contact_handle,
    account_names,
    "to",
    cc,
    bcc,
    extract,
    tags,
    tag_api_ids,
    message_api_id,
    conversation_api_id,
    new_conversation,
    first_response,
    business_hours,
    subject,
    segment_start,
    segment_end,
    segment_closed,
    last_segment_activity,
    run_timestamp as snowflake_ingestion_timestamp
from {{ source('api', 'front_messages_api_data') }}
