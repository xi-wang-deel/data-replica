{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    id,
    group_id,
    user_id
from {{ source('zendesk_support', 'group_member') }}
