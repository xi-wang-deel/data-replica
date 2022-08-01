{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

select
    edd1_check_id,
    created_at,
    screening_id,
    check_type,
    updated_at
from {{ ref('edd1_checks_snapshot') }}