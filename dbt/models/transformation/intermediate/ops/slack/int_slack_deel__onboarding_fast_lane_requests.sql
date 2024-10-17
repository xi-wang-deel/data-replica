-- int_slack_deel__onboarding_fast_lane_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'ops',
    tags = ['hourly'],
  )
}}
--this intermediate layer is used to filter only messages sent through slack channel #onboarding-fast-lane
with final as (
    select

        -- IDs
        channel_message_id,

        -- Strings
        concat(split_part(split_part(message_analytics['Requester:']::text, ' from', 1), '@', 2), '@deel.com') as requester_email,
        iff(
            concat(split_part(split_part(message_analytics['Onboarding Manager:']::text, ' from', 1), '@', 2), '@deel.com') = '@deel.com',
            null,
            concat(split_part(split_part(message_analytics['Onboarding Manager:']::text, ' from', 1), '@', 2), '@deel.com')
        ) as onboarding_manager_email,
        message_analytics['Customer Name:']::text as customer_name,
        message_analytics['Business Unit:']::text as corresponding_business_unit,
        message_analytics['Type:']::text as type,
        message_analytics['What problem are you experiencing?:']::text as what_problem_are_you_experiencing,
        message_analytics['Link:']::text as link,
        get_path(parse_json(message_data), 'reactions[0].name')::text as emoji_reactions,

        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- JSON

    from {{ ref('stg_slack_deel__knime_channel_messages') }}
    where slack_channel_name = 'onboarding'
)

select *
from final
