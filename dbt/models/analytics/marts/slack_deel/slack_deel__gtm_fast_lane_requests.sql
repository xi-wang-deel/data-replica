-- slack_deel__gtm_fast_lane_requests.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'slack_deel',
    tags = ['hourly'],
    persist_docs={"relation": true, "columns": true}
  )
}}

with final as (
    select

        -- IDs
        channel_message_id,

        -- Strings
        requester_email,
        department,
        opportunity_stage,
        slack_channel,
        corresponding_business_unit,
        customer_name,
        customer_type,
        customer_country,
        question_topic,
        request_detail,
        emoji_reactions,

        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- JSON

    from {{ ref('int_slack_deel__gtm_fast_lane_requests') }}
)

select *
from final
