{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select

    sla_policy_id,
    sla_policy_updated_at,
    priority,
    metric,
    target

from {{ source('zendesk_support', 'sla_policy_metric_history') }}
