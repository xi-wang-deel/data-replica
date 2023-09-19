-- fact_deel_treasury_financial_account_balances_transactions_diffs.sql

{{
  config(
    materialized = "table",
    unique_key = "transaction_diff_id",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["hourly"]
  )
}}

with final as (
    select
        -- IDs
        transaction_diff_id,
        financial_account_id,
        -- Strings

        -- Numerics
        transactions_sum,
        balance_diff,
        calculation_day,
        -- Booleans

        -- Dates

        -- Timestamps
        created_at
        -- Semi-structured data

    from
        {{ ref('stg_deel_treasury__financial_account_balances_transaction_diffs') }}
)

select *
from final
