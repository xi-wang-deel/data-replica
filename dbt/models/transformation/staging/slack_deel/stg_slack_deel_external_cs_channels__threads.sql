-- stg_slack_deel_external_cs_channels__threads

{{
  config(
    materialized = 'view',
    schema = 'slack_deel',
    tags = ['hourly'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        client_msg_id as slack_cs_thread_client_msg_id,
        channel_id as slack_cs_thread_channel_id,

        -- Strings
        text as slack_cs_thread_text,
        team as slack_cs_thread_team,
        type as slack_cs_thread_type,
        latest_reply as slack_cs_thread_latest_reply,
        user as slack_cs_thread_user,

        -- Numerics
        reply_count as slack_cs_thread_reply_count,
        reply_users_count as slack_cs_thread_reply_users_count,
        float_ts as slack_cs_thread_float_ts,

        -- Booleans
        subscribed as slack_cs_thread_is_subscribed,

        -- Timestamps
        to_timestamp(to_number(thread_ts)) as slack_cs_thread_created_at,
        to_timestamp(to_number(ts)) as slack_cs_thread_message_at,
        to_timestamp(flow_published_at) as slack_cs_thread_published_at,

        -- JSON / Variants
        blocks as slack_cs_thread_blocks,
        reply_users as slack_cs_thread_reply_users,
        flow_document as slack_cs_thread_flow_document

    from
        {{ source('slack_deel_external_stream', 'threads') }}
)

select *
from final
