{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select

    ticket_id,
    sla_policy_id,
    policy_applied_at

from {{ source('zendesk_support', 'ticket_sla_policy') }}
