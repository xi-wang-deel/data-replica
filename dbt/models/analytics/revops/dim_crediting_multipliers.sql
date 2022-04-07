{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revops",
    tags = ["hourly", "revenue"]
) }}

select
    segment,
    region,
    window_days_from,
    window_days_to,
    multiplier,
    valid_from,
    valid_to
from {{ source('google_sheets', 'credit_period_multipliers') }}