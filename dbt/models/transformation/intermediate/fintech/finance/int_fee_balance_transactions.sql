-- int_fee_balance_transactions.sql

{{
  config(
    materialized = 'table',
    unique_key = 'fee_balance_transaction_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with fee_balance_transactions as (
    select
        *,
        case
            when type in (
                'PREPAID_BILLING_FUNDING', 'PREPAID_BILLING_EXPIRED_CREDIT', 'PREPAID_BILLING_REFUND',
                'PREPAID_BILLING_ROLLOVER_CREDIT', 'PREPAID_BILLING_DEBIT', 'PREPAID_BILLING_REFUND_CREDIT'
            ) then 'prepaid_billing_credits'
            when type in (
                'LOYALTY_CREDITS_FUNDING', 'LOYALTY_CREDITS_DEBIT', 'PARTNER_CREDITS_FUNDING', 'PARTNER_CREDITS_DEBIT',
                'DEEL_CREDIT_SPENDING', 'DEEL_CREDIT_FUNDING', 'DEEL_CREDIT_EXPIRED_CREDIT'
            ) then 'deel_granted_credits'
        end as balance_type
    from {{ ref('stg_deel_public__fee_balance_transactions') }}
    -- this org is currently not included in test orgs because it's missing creator id field, so we add it manually
    where
        organization_id != 6810
        and {{ filter_out_test_org_id('organization_id') }}
        and canceled_at is null
),

final as (
    select
        -- IDs
        fee_balance_transaction_id,
        invoice_id,
        organization_id,
        legal_entity_id,
        -- Strings
        type,
        product_type,
        -- Numerics
        amount,
        sum(case when balance_type = 'prepaid_billing_credits' then amount else 0 end)
            over (partition by organization_id order by created_at)
            as prepaid_billing_credits_balance_usd,
        sum(case when balance_type = 'deel_granted_credits' then amount else 0 end)
            over (partition by organization_id order by created_at)
            as deel_granted_credits_balance_usd,
        -- Booleans
        row_number() over (partition by organization_id order by created_at desc) = 1 as is_current_balance,
        row_number()
            over (
                partition by organization_id, created_at::date
                order by created_at desc
            )
        = 1 as is_eod_balance,
        -- Dates
        -- Timestamps
        created_at,
        updated_at,
        canceled_at
        -- Semi-structured data
    from fee_balance_transactions
)

select * from final
