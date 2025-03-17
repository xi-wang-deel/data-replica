-- stg_slack_deel__knime_channel_messages.sql

{{
  config(
    materialized = 'table',
    schema = 'slack_deel',
    tags = ['hourly']
  )
}}
--this staging layer is used to get and classify messages sent through different slack channels. Messages have different formats & purposes so we can parse them in here, this is done in the intermediate layer for each different project
with channel_messages as (
    select
        channel_message_id::string as channel_message_id,
        channel_name,
        created_at,
        updated_at,
        parse_json(message_data) as message_data,
        parse_json(message_analytics) as message_analytics
    from
        {{ source('knime_slack', 'channel_messages') }}
    qualify row_number() over (partition by channel_message_id order by created_at desc) = 1
),

emoji_reactions as (
    select
        c.channel_message_id,
        listagg(r.value['name'], ', ') as emoji_reactions
    from
        channel_messages as c,
        lateral flatten(c.message_analytics['reactions']) as r
    group by all
),

final as (
    select

        -- IDs
        c.channel_message_id,
        c.channel_name as slack_channel_id,

        -- Strings
        case
            when c.channel_name = 'C03EHCA0GM6' then 'onboarding'
            when c.channel_name = 'C048CGP569Y' then 'gtm'
            when c.channel_name = 'C048CGTJGG2' then 'support'
            when c.channel_name = 'C047X16HSAU' then 'financial_doc'
            when c.channel_name = 'C032M8YMEM6' then 'support-zendesk-issue-reporting'
            when c.channel_name = 'C0780CQAE4W' then 'mobility-discount-request'
            when c.channel_name = 'C05PFD9KMPE' then 'sales-deal-desk'
            when c.channel_name = 'C07S1CH0EE8' then 'support-to-success'
        end as slack_channel_name,
        e.emoji_reactions,
        c.message_analytics['Message']::text as message,
        c.message_analytics['Opportunity_ID']::text as opportunity_id,
        c.message_analytics['User']::text as slack_user,
        c.message_analytics['Error']::text as error,

        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        c.created_at,
        c.updated_at,

        -- JSON
        c.message_data,
        c.message_analytics

    from channel_messages as c
        left join emoji_reactions as e
            on c.channel_message_id = e.channel_message_id
)

select *
from final
