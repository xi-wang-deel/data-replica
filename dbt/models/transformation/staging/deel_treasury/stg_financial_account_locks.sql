-- stg_financial_account_locks.sql
{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id,
        financial_account_id,
        -- Strings

        -- Numerics
        opening_balance,
        closing_balance,
        balance_diff,
        transactions_count,
        transactions_total,
        balance_transactions_diff,
        balance_transactions_match,
        -- Booleans
        is_locked,
        -- Dates
        cycle,
        -- Timestamps
        created_at,
        updated_at
        -- semi-structured data
    from {{ source('deel_treasury', 'financial_account_locks') }}
    where not _fivetran_deleted
)

select *
from final
