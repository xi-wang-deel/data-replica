{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revops",
    tags = ["hourly", "revenue"],
    enabled = False
) }}

select
    segment,
    region,
    window_days_from::number as window_days_from,
    window_days_to::number as window_days_to,
    multiplier::float as multiplier,
    valid_from::text as valid_from,
    valid_to::text as valid_to
from {{ source('google_sheets_inhouse_ingestion', 'credit_period_multipliers') }}
