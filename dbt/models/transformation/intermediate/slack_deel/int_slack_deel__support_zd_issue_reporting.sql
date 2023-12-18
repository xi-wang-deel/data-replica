-- int_slack_deel__support_zd_issue_reporting.sql

{{
  config(
    materialized = 'view',
    schema = 'slack_deel',
    tags = ['hourly'],
  )
}}
--this intermediate layer is used to filter only messages sent through slack channel #support-zendesk-issue-reporting
with final as (
    select

        -- IDs
        channel_message_id,

        -- Strings
        message_analytics['People Impacted:']::text as people_impacted,
        message_analytics['Issue Category:']::text as issue_category,
        concat(trim(message_analytics['Requester:']::text, '@'), '@deel.com') as requester_email,
        concat(trim(message_analytics['Shift Manager:']::text, '@'), '@deel.com') as shift_manager,
        message_analytics['Issue Description:']::text as issue_description,
        message_analytics['Steps to Reproduce:']::text as steps_to_reproduce,
        message_analytics['Relevant Links:']::text as relevant_links,
        emoji_reactions,
        case
            when emoji_reactions ilike '%x%' then 'x'
            when emoji_reactions ilike '%white_check_mark%' then 'white_check_mark'
            when emoji_reactions ilike '%repeat%' then 'repeat'
            when emoji_reactions ilike '%ticket%' then 'ticket'
            when emoji_reactions ilike '%alert%' then 'alert'
            when emoji_reactions ilike '%eyes%' then 'eyes'
        end as emoji_handling_process,

        -- Numerics


        -- Booleans
        message_analytics['Troubleshooting Completed:']::text as is_troubleshooting_completed,


        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- JSON

    from {{ ref('stg_slack_deel__channel_messages') }}
    where slack_channel_name = 'support-zendesk-issue-reporting'
)

select *
from final
