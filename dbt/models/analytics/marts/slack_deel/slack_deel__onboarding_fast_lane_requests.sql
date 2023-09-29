-- slack_deel__onboarding_fast_lane_requests.sql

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
        onboarding_manager_email,
        customer_name,
        corresponding_business_unit,
        type,
        what_problem_are_you_experiencing,
        link,
        emoji_reactions,

        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- JSON

    from {{ ref('int_slack_deel__onboarding_fast_lane_requests') }}
)

select *
from final
