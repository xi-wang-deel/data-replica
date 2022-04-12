{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select 
    automation_rule_id,
    name,
    type,
    is_active
from 
    {{active_snapshot('automation_rules_snapshot') }}
