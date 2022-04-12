{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select
    seniority_id,
    seniority_level,
    seniority_name,
    is_enabled
from
    {{ active_snapshot('seniority_snapshot') }}
