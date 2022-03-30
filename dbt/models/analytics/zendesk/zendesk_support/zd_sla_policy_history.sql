{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    id,
    updated_at,
    title,
    description,
    created_at

from {{ source('zendesk_support', 'sla_policy_history') }}
