{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    id,
    assignee_id,
    requester_id,
    ticket_id,
    score,
    comment,
    created_at

from {{ source('zendesk_support', 'satisfaction_rating') }}
where score != 'offered'