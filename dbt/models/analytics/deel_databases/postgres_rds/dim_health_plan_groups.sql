{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select 
    health_plan_group_id,
    health_provider_id,
    name,
    index,
    created_at,
    updated_at
from {{ active_snapshot('health_plan_groups_snapshot') }}
