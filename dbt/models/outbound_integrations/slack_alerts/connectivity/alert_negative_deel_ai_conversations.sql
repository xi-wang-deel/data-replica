-- alert_negative_deel_ai_conversations.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with all_data as (
    select
        a.user_category,
        a.feedback_group,
        a.feedback,
        a.conversation_id,
        a.profile_id,
        a.created_at,
        a.reason_for_chat,
        a.has_flagged_problem,
        a.has_asked_for_knowledge,
        a.has_wanted_perform_action,
        a.has_asked_for_documents,

        a.chat_support_conversation_status,
        tickets.status,
        concat(
            'https://wiki.deel.network/a/ai-conversations/',
            cast(a.conversation_id as string)
        ) as open_deel_link,
        concat(
            'https://letsdeel.zendesk.com/agent/tickets/',
            cast(a.ticket_ids[0] as string)
        ) as zendesk_link,
        case
            when a.user_category = 'chat_support_client' then 'client' else
                a.worker_type
        end as user_type,
        date(a.created_at) as conversation_date,
        listagg(
            concat(
                'Q: ',
                a.question,
                char(10),
                char(10),
                'A: ',
                a.answer,
                char(10),
                char(10)
            ),
            ','
        ) within group (order by a.conversation_id) as full_convo

    from {{ ref('fact_deel_ai_conversations') }} as a
        left join {{ ref('zendesk_support_deel__tickets') }} as tickets
            on a.ticket_ids[0] = tickets.ticket_id

    where
        a.is_negative_feedback = true
        and a.created_at between timestampadd(
            'hour', -6, current_timestamp
        ) and timestampadd('hour', -3, current_timestamp)
        and a.user_category = 'deel_everywhere'
    group by all

)

select
    concat(
        '**⚠️Negative Feedback on Deel AI message**\n',
        '🔍 *User Category*: ',
        coalesce(cast(user_category as text), 'N/A'),
        '\n',
        '🗨️ *Feedback Group*: ',
        coalesce(cast(feedback_group as text), 'N/A'),
        '\n',
        '📢 *Feedback*: ', coalesce(cast(feedback as text), 'N/A'), '\n',
        '🆔 *Conversation ID*: ',
        coalesce(cast(conversation_id as text), 'N/A'),
        '\n\n',
        '📅 *Conversation Date*: ',
        coalesce(cast(conversation_date as text), 'N/A'),
        '\n',
        '💬 *Full Conversation*: <',
        coalesce(cast(full_convo as text), 'N/A'),
        '>\n\n',
        '👤 *Profile ID*: ',
        coalesce(cast(profile_id as text), 'N/A'),
        '👤 *User Type*: ',
        coalesce(cast(user_type as text), 'N/A'),
        '\n\n',

        '**Chat Context:**\n',
        '- Reason for Chat: ',
        coalesce(cast(reason_for_chat as text), 'N/A'),
        '\n',
        '- Flagged Problem: ',
        coalesce(cast(has_flagged_problem as text), 'No'),
        '\n',
        '- Asked for Knowledge: ',
        coalesce(cast(has_asked_for_knowledge as text), 'No'),
        '\n',
        '- Wanted to Perform Action: ',
        coalesce(cast(has_wanted_perform_action as text), 'No'),
        '\n',
        '- Asked for Documents: ',
        coalesce(cast(has_asked_for_documents as text), 'No'),
        '\n\n',

        '**Support Details:**\n',
        '- *Chat Support Status*: ',
        coalesce(cast(chat_support_conversation_status as text), 'N/A'),
        '\n',
        '- *Current Zendesk Ticket Status*: ',
        coalesce(cast(status as text), 'N/A'),
        '\n\n',

        '**Links:**\n',
        '- Deel: <', coalesce(cast(open_deel_link as text), 'N/A'), '>\n',
        '- Zendesk: <', coalesce(cast(zendesk_link as text), 'N/A'), '>\n'

    ) as slack_message

from all_data
