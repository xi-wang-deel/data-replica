{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select
    user_id,
    normalized_email as email,
    signup_route,
    source,
    other_source_input,
    created_at,
    updated_at,
    verified_at,
    logged_out_at,
    resetted_at
from {{ active_snapshot('user_snapshot') }}

