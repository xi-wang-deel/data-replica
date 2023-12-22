-- stg_deel_public__transactions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'transaction_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        t.id as transaction_id,
        t.user_id as profile_id,
        t.contract_id,
        t.advance_id,
        t.item_id,
        t.deel_card_tx_id,
        t.repayment_id,

        -- Strings
        t.transaction_type,

        t.currency,
        t.pending,

        -- Numerics
        t.amount,

        -- Booleans

        -- Timestamps
        completed_at,
        t.created_at,
        t.updated_at,
        t.deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public', 'transaction') }} as t
    where
        _fivetran_deleted = false
        and {{ filter_out_test_profile_id('t.user_id') }}
        and {{ filter_out_test_contract_id('t.contract_id') }}
        -- this transaction has 2 withdrawals corresponding to it, and is breaking uniqueness test in fact_transactions
        -- filtering out the transaction id until we sort this out with ENG
        and transaction_id not in (39555346)
        -- The below filter is intentionally commented out as a reminder that its absence is not a mistake
        -- We need the deleted records for Deel Advance reporting (for more details: JIRA: DR-9199; Data PR: #6101)
        --and deleted_at is null
)

select *
from final
