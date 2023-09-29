-- int_slack_deel__gtm_fast_lane_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'slack_deel',
    tags = ['hourly'],
  )
}}
--this intermediate layer is used to filter only messages sent through slack channel #gtm-fast-lane
with final as (
    select

        -- IDs
        channel_message_id,

        -- Strings
        concat(split_part(split_part(message_analytics['Requester:']::text, ' from', 1), '@',2), '@deel.com') as requester_email,
        split_part(message_analytics['Requester:']::text, 'from', 2) as department,
        message_analytics['Stage:']::text as opportunity_stage,
        replace(message_analytics['Channel:']::text, 'No', null) as slack_channel,
        message_analytics['Business Unit:']::text as corresponding_business_unit,
        message_analytics['Customer Name:']::text as customer_name,
        message_analytics['Customer Type:']::text as customer_type,
        iff(message_analytics['Customer Country:']::text = '', null, message_analytics['Customer Country:']::text) as customer_country,
        message_analytics['Question Topic:']::text as question_topic,
        message_analytics['Request:']::text as request_detail,
        get_path(parse_json(message_data), 'reactions[0].name')::text as emoji_reactions,

        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- JSON

    from {{ ref('stg_slack_deel__channel_messages') }}
    where slack_channel_name = 'gtm'
)

select *
from final
