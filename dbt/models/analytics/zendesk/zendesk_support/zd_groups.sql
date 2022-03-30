{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    id,
    created_at,
    name,
    updated_at,
    url
/*from {{ source('zendesk_support', 'group') }}*/
from raw.zendesk_support."GROUP"
