{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    ticket_id,
    date_trunc('hour', timestamp) as chat_created_at,
    actor_name as agent_chatting
from
    {{ ref('zd_ticket_audit_event_history') }}
where actor_type = 'agent'
    and message is not null
group by 1,2,3
order by 1 desc


