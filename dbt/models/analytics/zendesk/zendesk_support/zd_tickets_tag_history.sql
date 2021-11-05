{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    tag,
    tagged,
    ticket_id,
    user_id,
    updated
from {{ source('zendesk_support', 'ticket_tag_history') }}
