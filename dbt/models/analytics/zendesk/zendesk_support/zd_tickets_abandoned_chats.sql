{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with frt as (
    select
       tchat.ticket_id,
       min(tchat.timestamp) as response_time
    from {{ ref('zd_ticket_audit_event_history') }} as tchat
    where tchat.actor_type in ('agent')
        and tchat.type in ('ChatMessage', 'ChatFileAttachment')
    group by 1
),

user_max_chat as (
    select
        tchat.ticket_id,
        max(tchat.timestamp) as enduser_last_chat
    from {{ ref('zd_ticket_audit_event_history') }} as tchat
    where tchat.actor_type in ('end-user')
        and tchat.type in ('ChatMessage', 'ChatFileAttachment')
    group by 1
)

select
    t.created_at,
    b.ticket_id,
    b.response_time,
    iff(b.response_time >= (t.created_at + interval '5 minute'), true, false) as first_response_time_higher_5m,
    iff(ux.enduser_last_chat < b.response_time, true, false) as user_never_replied_back,
    iff( b.response_time >= (t.created_at + interval '5 minute')
        and ux.enduser_last_chat < b.response_time
        and tg.tag = 'other__user_is_non-responsive_from_the_initial_message', true, false) as enduser_abandoned_after_5m_frt,
    count_if(tg.tag = 'other__user_is_non-responsive_from_the_initial_message') as tags_non_responsive

from frt as b
inner join {{ source('zendesk_support', 'ticket') }} as t
     on b.ticket_id = t.id
left join {{ source('zendesk_support', 'ticket_tag') }} as tg
     on t.id = tg.ticket_id
left join user_max_chat as ux
     on ux.ticket_id = b.ticket_id
where tg.tag = 'other__user_is_non-responsive_from_the_initial_message'
group by 1, 2, 3, 4, 5, 6
order by b.ticket_id
