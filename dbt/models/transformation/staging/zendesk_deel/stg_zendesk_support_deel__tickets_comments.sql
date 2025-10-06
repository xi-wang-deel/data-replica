-- stg_zendesk_support_deel__tickets_comments.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select     --- This is for every channel but chats (chats come from API request zendesk_chats endpoint)

        -- IDs
        tc.id as comment_id,
        tc.ticket_id,
        tc.user_id,

        -- Strings
        case
            when
                tc.body like '_Client updated the thread: Slack thread._%'
                or tc.body like '_Deel User updated the thread: Slack thread._%'
                then tc.body
            else regexp_replace(tc.body, '(^|\n)>[^\n]*\n?', '\1')
        end as body, -- removing quoted historical content from email messages, but leaving them for slack
        tc.via_channel,

        -- Numerics

        -- Booleans
        tc.facebook_comment as is_facebook_comment,
        tc.public as is_public,
        tc.tweet as is_tweet,
        tc.voice_comment as is_voice_comment,

        -- Dates

        -- Timestamps
        tc.created

        -- Semi-structured data

    from {{ source('zendesk_support', 'ticket_comment') }} as tc
)

select *
from final
