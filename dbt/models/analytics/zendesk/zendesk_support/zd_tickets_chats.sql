{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with chat_first_response as (
    select
        ticket_id,
        min(timestamp) as chat_first_response
        --count(message) as agent_messages_count
    from
        {{ ref('zd_ticket_audit_event_history') }}
    where actor_type = 'agent'
        and message is not null
    group by 1
),

agent_messages_count as (
    select
        event_id,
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
        u.support_team_lead,
        u.pod_affiliation
        from {{ ref('zd_users') }} as u
    where u.role = 'agent'
),

group_window as (
    select
        t.ticket_id,
        t.field_name,
        t.updated,
        t.group_name,
        t.group_updated_at,
        t.group_assigned,
        lead(t.group_updated_at) over (partition by t.ticket_id order by t.group_updated_at) as next_group_update
    from
    {{ ref('zd_tickets_field_history') }} as t
    where t.field_name = 'group_id'
    order by t.updated desc
)

select
    c.ticket_id,
    c.conversation_id,
    c.conversation_start,
    c.event_created_at as conversation_end,
    c.assigned_agent_id,
    c.assigned_agent,
    al.support_team_lead,
    al.pod_affiliation,
    gw.group_assigned,
    datediff(seconds, c.conversation_start, c.event_created_at) as conversation_lenght,
    cfr.chat_first_response,
    amc.agent_messages_count
from
    events_calculations as c
left join chat_first_response as cfr
    on cfr.ticket_id = c.ticket_id
left join agent_messages_count as amc
    on amc.event_id = c.conversation_id
left join agent_lead as al
    on al.id = c.assigned_agent_id
left join group_window as gw
    on c.ticket_id = gw.ticket_id
    and (c.conversation_start >= gw.updated and c.conversation_start <= gw.next_group_update and c.event_created_at <= gw.next_group_update
            or c.conversation_start >= gw.updated and c.conversation_start <= current_date)
where c.type = 'ChatLeave' and c.assigned_agent_id != c.actor_id
qualify row_number() over(partition by c.ticket_id, c.conversation_start order by c.conversation_start) = 1
order by 1 desc, 3 asc



