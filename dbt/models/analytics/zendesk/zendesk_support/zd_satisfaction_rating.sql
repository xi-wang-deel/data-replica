{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    sr.id,
    sr.assignee_id,
    sr.requester_id,
    ur.name as agent_scored,
    sr.ticket_id,
    sr.score,
    sr.comment,
    sr.created_at
from {{ source('zendesk_support', 'satisfaction_rating') }} as sr
    left join {{ source('zendesk_support', 'user') }} as ur
            on assignee_id = ur.id
where score != 'offered'