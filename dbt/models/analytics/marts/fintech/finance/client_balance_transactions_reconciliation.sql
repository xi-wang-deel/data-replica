-- client_balance_transactions_reconciliation

{{
  config(
    materialized = 'table',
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
        client_balance_transaction_oid,
        idempotency_key,
        financial_transaction_id,
        -- Strings
        currency,
        type,
        join_type,

        -- Numerics
        amount,
        amount_usd,
        amount_diff_lc,

        -- Booleans
        is_paired,
        is_amount_consistent_lc,
        -- Dates

        -- Timestamps
        available_at,
        created_at
        -- Semi-structured data
    from {{ ref('int_client_balance_transactions_reconciliation') }}
)

select *
from final
