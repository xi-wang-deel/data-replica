-- treasury_forecast_facts.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform'],
    enabled = false
) }}

select
    -- IDs
    forecast_fact_id,
    financial_account_id,
    forecast_category_id,
    -- Strings
    forecast_type,
    -- Numerics
    amount,
    -- Booleans

    -- Dates
    forecast_date,

    -- Timestamps
    created_at
    -- Semi-structured data

from {{ ref('stg_deel_treasury__forecast_facts') }}
