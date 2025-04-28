-- client_balance_transactions_reconciliation

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        unique_key,
        client_balance_transaction_id,
        organization_id,
        item_id,
        adjusted_item_id,
        payments_transaction_id,
        client_balance_transaction_oid,
        idempotency_key,
        financial_transaction_id,
        -- Strings
        currency,
        withdrawal_settlement_currency,
        type,
        adjusted_type,
        join_type,

        -- Numerics
        amount,
        amount_usd,
        withdrawal_settlement_amount,
        amount_diff_lc,
        cumulative_sum_amount_local_currency,
        cumulative_sum_amount_usd,

        -- Booleans
        is_current_balance,
        is_eod_balance,
        is_paired,
        is_amount_consistent_lc,
        is_possible_double_refund,
        is_possible_duplicated_movement,
        -- Dates

        -- Timestamps
        available_at,
        created_at
        -- Semi-structured data
    from {{ ref('int_client_balance_transactions_reconciliation') }}
)

select *
from final
