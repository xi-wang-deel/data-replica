{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    ticket_id,
    min(timestamp) as chat_first_response
from
    {{ ref('zd_ticket_audit_event_history') }}
where actor_type = 'agent'
and message is not null
group by 1


