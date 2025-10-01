-- stg_zendesk_support_deel__tickets_comments.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    incremental_strategy = 'delete+insert',
    unique_key = 'comment_id',
    schema = 'zendesk_support',
    on_schema_change = 'sync_all_columns',
    tags = ['zendesk_support']
) }}

with ticket_comments_base as (
    select
        tc.id as comment_id,
        ta.ticket_id,
        tc.author_id as user_id,
        tc.body,
        tc."via/channel" as via_channel,
        tc.public,
        tc."via/channel" = 'voice' as voice_comment,
        tc."via/channel" = 'twitter' as tweet,
        tc."via/channel" = 'facebook_post' as facebook_comment,
        tc.created_at
    from {{ source('zendesk_support_stream', 'ticket_comments') }} as tc
        inner join {{ source('zendesk_support_stream', 'ticket_audits') }} as ta
            on tc.audit_id = ta.id
),

final as (
    select     --- This is for every channel but chats (chats come from API request zendesk_chats endpoint)

        -- IDs
        tc.comment_id,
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
        tc.created_at::timestamp_tz as created

        -- Semi-structured data

    from ticket_comments_base as tc

    {% if is_incremental() %}
        {% set max_created_query %}
                    select max(created) from {{ this }}
        {% endset %}
        {% set max_created = run_query(max_created_query) %}
        {% if max_created and max_created[0][0] %}
            where tc.created_at >= '{{ max_created[0][0] }}'
        {% endif %}
    {% endif %}
)

select *
from final
