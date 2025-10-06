-- int_reconciliation_withdrawals

{{
  config(
    materialized = 'table',
    unique_key = 'financial_transaction_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        tt.financial_transaction_id,
        tr.deel_platform_id as withdrawal_id,
        tt.reconciliation_id,
        acc.financial_account_id,
        tr.receiver_id,
        -- Strings
        tt.provider,
        tr.type,
        tt.currency,
        tt.provider_tax_fee_currency,
        tt.direction,
        -- Numerics
        tr.attachment_counter_party_currency,
        tr.attachment_counter_party_amount,
        tt.amount,
        tt.usd_amount,
        tt.fee,
        tt.counter_party_amount,
        tt.provider_tax_fee,
        tr.attachment_currency,
        tr.attachment_amount,
        tt.provider_rate,
        tt.provider_fx_rate,
        tt.provider_official_fx_rate,
        tt.market_fx_rate,
        -- Booleans
        tr.is_reconciled,
        tr.is_processed,
        -- Dates
        -- Timestamps
        tr.reconciled_at,
        tt.created_at
        -- Semi-structured data    

    from
        {{ ref('int_treasury_transactions') }} as tt
        left join {{ ref('int_treasury_account') }} as acc
            on tt.financial_account_id = acc.financial_account_id
        left join {{ ref('int_treasury_reconciliations') }} as tr
            on tt.reconciliation_id = tr.reconciliation_id
    where
        tr.deel_platform_type = 'Withdrawal'
)

select *
from final
