-- dim_treasury_financial_institution.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

select
    -- IDs
    financial_institution_id,
    -- Strings
    country,
    address,
    city,
    type,
    legal_name,
    provider,
    state,
    -- Numerics
    zip_code,
    -- Booleans

    -- Dates
    created_at
    -- Timestamps

    -- Semi-structured data

from {{ ref('stg_deel_treasury__institutions') }}
