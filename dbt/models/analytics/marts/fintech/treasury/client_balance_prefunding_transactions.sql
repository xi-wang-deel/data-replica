-- client_balance_prefunding_transactions

{{
  config(
    materialized = 'table',
    unique_key = 'client_balance_transaction_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

select
    -- IDs
    client_balance_transaction_id,
    organization_id,
    -- Strings
    type,
    currency,
    -- Numerics
    amount,
    balance_lc,
    amount_usd,
    balance_usd,
    -- Booleans
    is_eod_balance,
    -- Dates
    -- Timestamps
    created_at
    -- Semi-structured data
from {{ ref('int_client_balance_prefunding_transactions') }}
