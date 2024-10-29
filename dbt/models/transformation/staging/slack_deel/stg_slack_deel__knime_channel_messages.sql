-- stg_slack_deel__knime_channel_messages.sql

{{
  config(
    materialized = 'view',
    schema = 'slack_deel',
    tags = ['hourly'],
  )
}}
--this staging layer is used to get and classify messages sent through different slack channels. Messages have different formats & purposes so we can parse them in here, this is done in the intermediate layer for each different project
with channel_messages as (
    select *
    from
        {{ source('knime_slack', 'channel_messages') }}
),

emoji_reactions as (
    select
        c.channel_message_id::string as channel_message_id,
        listagg(r.value['name'], ', ') as emoji_reactions
    from
        channel_messages as c,
        lateral flatten(parse_json(c.message_analytics)['reactions']) as r
    {{ dbt_utils.group_by(n=1) }}
),

final as (
    select

        -- IDs
        c.channel_message_id::string as channel_message_id,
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
        end as slack_channel_name,
        e.emoji_reactions,

        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        c.created_at,
        c.updated_at,

        -- JSON
        parse_json(c.message_data) as message_data,
        parse_json(c.message_analytics) as message_analytics

    from channel_messages as c
        left join emoji_reactions as e
            on c.channel_message_id = e.channel_message_id
)

select *
from final
