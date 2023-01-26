{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select     --- This is for every channel but chats (chats come from API request zendesk_chats endpoint)

    -- IDs
    tc.id as comment_id,
    tc.ticket_id,
    tc.user_id,

    -- Strings
    tc.body,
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


