-- stg_deel_treasury__financial_account_balances_transaction_diffs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as transaction_diff_id,
        financial_account_id,

        -- Numerics
        transactions_sum,
        balance_diff,

        -- Dates
        calculation_day,

        -- Timestamps
        created_at,
        _fivetran_deleted,
        _fivetran_synced

    from {{ source('deel_treasury', 'financial_account_balances_transactions_diffs') }}
    where _fivetran_deleted = false
)

select *
from final