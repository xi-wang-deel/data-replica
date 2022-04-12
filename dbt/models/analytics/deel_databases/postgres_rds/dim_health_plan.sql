{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select 
    health_plan_id,
    health_plan_group_id,
    name,
    price,
    currency,
    index,
    is_enabled,
    created_at,
    updated_at
from {{ active_snapshot('health_plans_snapshot') }}
