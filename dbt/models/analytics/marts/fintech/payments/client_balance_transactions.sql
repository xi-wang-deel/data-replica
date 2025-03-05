-- client_balance_transactions.sql

{{
  config(
    materialized = 'view',
    unique_key = 'client_balance_transaction_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

select
    -- IDs
    client_balance_transaction_id,
    organization_id,
    item_id,
    adjusted_item_id,
    payments_transaction_id,
    -- Strings
    client_balance_transaction_oid,
    idempotency_key,
    currency,
    type,
    adjusted_type,
    -- Numerics
    amount,
    amount_usd,
    notional_credit_base_rate,
    notional_debit_base_rate,

    -- Booleans

    -- Dates

    -- Timestamps
    available_at,
    created_at,
    cancelled_at

    -- Semi-structured data
from {{ ref('int_client_balance_transactions') }}
