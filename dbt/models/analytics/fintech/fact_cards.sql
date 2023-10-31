-- fact_cards.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "fintech",
    tags = ["hourly", "fintech"]
) }}

select
    -- IDs
    card_transaction_id,
    card_id,
    contractor_id,
    merchant_id,

    -- Strings
    transaction_currency,
    account_currency,
    type,
    status,
    replace(lower(decline_reason), '.', '') as decline_reason,
    auth_code,
    merchant_country,
    merchant_city,
    merchant_name,
    transaction_type,
    acquirer_country_code,
    combined_description,
    irs_description,

    -- Numerics
    transaction_amount,
    account_amount,
    mcc,

    -- Booleans
    is_irs_reportable,

    -- Dates

    -- Timestamps
    created_at,
    updated_at,
    transaction_at

    -- Semi-structured data

from {{ active_snapshot('card_transactions_snapshot') }}
