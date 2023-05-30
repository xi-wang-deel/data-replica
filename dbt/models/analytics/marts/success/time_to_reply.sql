-- time_to_reply

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily']
  )
}}

select
    -- IDs
    timetoreply_id,
    _line,

    -- Strings
    email,

    -- Numerics
    conversations_total,
    conversations_inbound,
    conversations_outbound,
    conversations_internal,
    conversations_with_replies,
    emails_received_total,
    emails_received_first,
    emails_received_replies,
    emails_received_forwards,
    emails_received_follow_ups,
    emails_sent_total,
    emails_sent_first,
    emails_sent_replies,
    emails_sent_forwards,
    emails_sent_follow_ups,
    avg_overall_reply_time_with_business_hours_seconds,
    avg_overall_reply_time_no_business_hours_seconds,
    avg_first_reply_time_with_business_hours_seconds,
    avg_first_reply_time_no_business_hours_seconds,
    avg_time_to_forward_with_business_hours_seconds,
    avg_time_to_forward_no_business_hours_seconds,
    _of_messages_replied_to_in_under_02_h_00_m,
    _of_messages_replied_to_in_under_04_h_00_m,
    _of_messages_replied_to_in_under_08_h_00_m,
    _of_messages_replied_to_in_under_16_h_00_m,

    -- Booleans

    -- Dates
    dt,

    -- Timestamps
    _modified,
    _fivetran_synced

    -- JSON
from {{ ref('stg_time_to_reply_deel__emails') }}
