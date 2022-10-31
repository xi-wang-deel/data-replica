{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hofy", "hourly", "transform"]
) }}

select *
from
    {{ active_snapshot('work_statements_snapshot') }}
