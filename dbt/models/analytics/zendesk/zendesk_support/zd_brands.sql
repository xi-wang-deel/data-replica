{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

select
    b.id,
    b.active,
    b.brand_url,
    b.default,
    b.name,
    b.subdomain,
    b.url
from {{ source('zendesk_support', 'brand') }} b
