{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}


select *
from {{ ref('leads_forecast_q422') }}