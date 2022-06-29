{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "spekit",
    tags = ["daily", "spekit"],
) }}

select
    spotlight_id,
    spotlight_created_date,
    spotlight_name,
    status,
    teams_assigned_to_spot
from
    {{ ref('spekit_spotlights') }}