{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

select 
    health_provider_id,
    name,
    home_page_url,
    created_at,
    updated_at
from {{ active_snapshot('health_providers_snapshot') }}
