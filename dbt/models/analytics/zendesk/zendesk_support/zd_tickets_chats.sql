{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with chat_first_response as (
    select
        ticket_id,
        min(timestamp) as chat_first_response,
        count(message) as agent_messages_count
    from
        {{ ref('zd_ticket_audit_event_history') }}
    where actor_type = 'agent'
        and message is not null
    group by 1
),

 events_base as (
    select
        ticket_id,
        event_id,
        timestamp,
        actor_name,
        actor_id,
        actor_type,
        type
    from
        {{ ref('zd_ticket_audit_event_history') }}
    where type in ('ChatJoin', 'ChatLeave')
    order by timestamp asc
),

events_calculations as (
    select
        ticket_id,
        event_id as conversation_id,
        timestamp as event_created_at,
        actor_name,
        actor_id,
        actor_type,
        type,
        lag(event_created_at) over (partition by event_id order by event_created_at asc) as conversation_start,
        lag(actor_name) over (partition by event_id order by event_created_at asc) as assigned_agent,
        lag(actor_id) over (partition by event_id order by event_created_at asc) as assigned_agent_id
    from events_base
),

agent_lead as (
    select
        u.id,
        u.support_team_lead
        from {{ ref('zd_users') }} as u
    where u.role = 'agent'
    )

select
    c.ticket_id,
    c.conversation_id,
    c.conversation_start,
    c.event_created_at as conversation_end,
    c.assigned_agent,
    al.support_team_lead,
    datediff(seconds, c.conversation_start, c.event_created_at) as conversation_lenght,
    cfr.chat_first_response,
    cfr.agent_messages_count
from
    events_calculations as c
left join chat_first_response as cfr
    on cfr.ticket_id = c.ticket_id
left join agent_lead as al
    on al.id = c.assigned_agent_id
where c.type = 'ChatLeave' and c.assigned_agent != c.actor_name
order by 1 desc, 3 asc


