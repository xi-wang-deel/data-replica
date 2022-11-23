{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
    -- IDs
    transaction_id,
    profile_id,
    contract_id,
    invoice_id,
    advance_id,
    item_id,
    deel_card_tx_id as card_transaction_id,
    repayment_id,
    team_id,

    -- Strings
    transaction_type,
    pending,
    currency as transaction_currency,

    -- Numerics
    amount,

    -- Booleans

    -- Dates

    -- Timestamps
    created_at,
    updated_at,
    completed_at

    -- Semi-structured data
from {{ active_snapshot('transactions_snapshot') }}

