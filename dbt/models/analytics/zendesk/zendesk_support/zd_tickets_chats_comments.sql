{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    ticket_id,
    date_trunc('hour', timestamp) as chats_in_timestamp,
    count( distinct actor_name) as count_distinct_agents_chatting
from
    {{ ref('zd_ticket_audit_event_history') }}
where actor_type = 'agent'
and message is not null
group by 1,2
order by 1 desc


