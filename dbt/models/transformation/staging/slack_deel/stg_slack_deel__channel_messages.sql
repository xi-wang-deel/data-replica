-- stg_slack_deel__channel_messages.sql

{{
  config(
    materialized = 'view',
    schema = 'slack_deel',
    tags = ['hourly'],
  )
}}
--this staging layer is used to get and classify messages sent through different slack channels. Messages have different formats & purposes so we can parse them in here, this is done in the intermediate layer for each different project
with final as (
    select

        -- IDs
        channel_message_id::string as channel_message_id,
        channel_name as slack_channel_id,

        -- Strings
        case
            when channel_name = 'C03EHCA0GM6' then 'onboarding'
            when channel_name = 'C048CGP569Y' then 'gtm'
            when channel_name = 'C048CGTJGG2' then 'support'
            when channel_name = 'C047X16HSAU' then 'financial_doc'
        end as slack_channel_name,

        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        created_at,
        updated_at,

        -- JSON
        parse_json(message_data) as message_data,
        parse_json(message_analytics) as message_analytics

    from {{ source('knime_slack', 'channel_messages') }}
)

select *
from final
