{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    tag,
    ticket_id
from {{ source('zendesk_support', 'ticket_tag') }}
