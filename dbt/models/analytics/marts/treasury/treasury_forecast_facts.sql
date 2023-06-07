{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select
    forecast_fact_id,
    financial_account_id,
    forecast_category_id,
    forecast_type,
    amount,
    forecast_date,
    metadata,
    created_at

from {{ active_snapshot('treasury_forecast_facts_snapshot') }}
