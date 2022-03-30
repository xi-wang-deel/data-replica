{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select

    id,
    user_id,
    organization_id
from {{ source('zendesk_support', 'organization_member') }}
