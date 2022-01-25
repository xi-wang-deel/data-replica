{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

with base as (
    select
        ticket_id,
        event_id,
        timestamp,
        actor_name,
        actor_type,
        type
    from {{ ref('zd_ticket_audit_event_history') }}
    where type in ('ChatJoin', 'ChatLeave')
    order by timestamp asc
),

calculations as (
    select
        ticket_id,
        event_id as conversation_id,
        timestamp,
        actor_name,
        actor_type,
        type,
        lag(timestamp) over (partition by event_id order by timestamp) as conversation_start,
        lag(actor_name) over (partition by event_id order by timestamp) as assigned_agent
    from base
)

select
    ticket_id,
    conversation_id,
    assigned_agent,
    datediff(seconds, conversation_start, timestamp) as conversation_lenght
from
calculations
where type = 'ChatLeave'
order by 1,2 desc


