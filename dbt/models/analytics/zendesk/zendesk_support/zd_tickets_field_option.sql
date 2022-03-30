{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    t.default,
    t.name,
    t.value
from {{ source('zendesk_support', 'ticket_field_option') }} t
