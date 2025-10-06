-- dim_treasury_external_financial_account.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

select
    -- IDs
    external_financial_account_id,
    external_legal_entity_id,
    -- Strings
    name,
    -- Numerics
    iban,
    swift,
    account_number,
    -- Booleans

    -- Dates

    -- Timestamps
    created_at,
    updated_at
    -- Semi-structured data

from {{ ref('stg_deel_treasury__external_accounts') }}
