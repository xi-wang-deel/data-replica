-- slack_deel__knime_channel_messages

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['hourly'],
    enabled = false
  )
}}

with final as (
    select

        -- IDs
        channel_message_id,
        slack_channel_id,

        -- Strings
        slack_channel_name,
        emoji_reactions,
        message,
        opportunity_id,
        slack_user,
        error,

        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        created_at,
        updated_at,

        -- JSON
        message_data,
        message_analytics
    from {{ ref('stg_slack_deel__knime_channel_messages') }}
)

select *
from final
