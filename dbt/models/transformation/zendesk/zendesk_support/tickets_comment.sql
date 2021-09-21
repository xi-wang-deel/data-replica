{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select

    id, ticket_id,
    created,
    body,
    facebook_comment,
    public,
    tweet,
    user_id,
    voice_comment
from {{ source('zendesk_support', 'ticket_comment') }}
