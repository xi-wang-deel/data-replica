{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

select 
    health_plan_id,
    name,
    price,
    currency,
    index,
    health_plan_group
from {{ active_snapshot('health_plans_snapshot') }}
