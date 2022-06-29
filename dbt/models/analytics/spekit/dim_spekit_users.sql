{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "spekit",
    tags = ["daily", "spekit"],
) }}

select
    user_id,
    first_name,
    last_name,
    user_email,
    user_teams
from
    {{ ref('spekit_users') }}