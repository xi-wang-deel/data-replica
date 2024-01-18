--int_zendesk_support_deel__tickets_abandoned_chats.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with chat_interactions as ( --we wanna see abandoned chats after initial response and enduser-max response
    select
        tchat.ticket_id,
        min(case when tchat.actor_type in ('agent') and tchat.type in ('ChatMessage', 'ChatFileAttachment') then tchat.timestamp end)
            as agent_response_time,
        max(case when tchat.actor_type in ('end-user') and tchat.type in ('ChatMessage', 'ChatFileAttachment') then tchat.timestamp end)
            as enduser_last_chat
    from
        {{ ref('stg_api_zendesk_support_deel__ticket_audit_event_history') }} as tchat
    group by 1
)

select
    t.created_at,
    b.ticket_id,
    b.agent_response_time,
    iff(b.agent_response_time >= (t.created_at + interval '5 minute'), true, false) as first_response_time_higher_5m,
    iff(b.enduser_last_chat < b.agent_response_time, true, false) as user_never_replied_back,
    iff(
        b.agent_response_time >= (t.created_at + interval '5 minute')
        and b.enduser_last_chat < b.agent_response_time
        and tg.tag = 'other__user_is_non-responsive_from_the_initial_message', true, false
    ) as enduser_abandoned_after_5m_frt,
    count_if(tg.tag = 'other__user_is_non-responsive_from_the_initial_message') as tags_non_responsive

from chat_interactions as b
    inner join {{ ref('stg_zendesk_support_deel__tickets') }} as t
        on b.ticket_id = t.ticket_id
    left join {{ ref('stg_zendesk_support_deel__tickets_tag') }} as tg
        on t.ticket_id = tg.ticket_id
where tg.tag = 'other__user_is_non-responsive_from_the_initial_message'
group by 1, 2, 3, 4, 5, 6
order by 2









-- IDs


-- Strings


-- Numerics


-- Booleans


-- Dates


-- Timestamps


-- Semi-structured data
