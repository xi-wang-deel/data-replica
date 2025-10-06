-- int_client_payment_statements

{{
  config(
    materialized = 'table',
    unique_key = 'invoice_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

-- THIS MODEL IS NOT TO BE USED FOR ANYTHING RELATED WITH INVOICES
-- data in this model is not yet ready to be used for invoicing purposes. However, we have been told
-- by engineering that it is needed to be used for payment ops, and stakeholders need a dashboard that uses this data
-- we're creating the model to use it for that, please don't use it for anything else
-- fintech team has identified issues with the table and it's considered unfinished

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

payments_transaction_info as (
    select distinct
        pti.organization_id,
        max(iff(
            pti.payment_type = 'client_payment'
            and pti.allocation_status in ('UNALLOCATED', 'PARTIALLY_ALLOCATED')
            and t.created_at > '2024-01-01', true, false
        ))
            over (partition by pti.organization_id) as is_org_to_be_allocated_since_2024 --True if the org has at least 1 payment transaction id to be allocated since 2024
    from {{ ref('stg_deel_admin__payments_transaction_info') }} as pti
        left join {{ ref('stg_deel_payments__transaction') }} as t
            on pti.payments_transaction_id = t.payment_transaction_id
),

final as (
    select
    -- Primary Key
        ps.payment_statement_id,

        -- IDs
        ps.team_id,
        ps.organization_id,

        -- Strings
        ps.payment_type,
        ps.payment_currency,
        ps.payment_method,
        ps.reconciliation_status,
        ps.status,

        -- Numerics
        ps.actual_amount_paid,
        ps.payment_processing_fee,
        ps.allocated_amount,
        ps.payment_amount_due,
        ps.payment_amount,
        ps.fee_credit_applied,
        ps.amount,
        ps.reconciled_amount,
        ps.payment_balance_amount,
        ps.deel_fee,
        ps.exchange_fee,
        ps.fx_exchange_fee_payment_currency,
        ps.ps_payment_currency_rate,
        ps.ps_fx_risks,
        ps.ps_fx_risk,
        round(iff(ps.payment_currency in ('USD', 'USDC'), 1, coalesce(ps.ps_payment_currency_rate, fx.fx_rate)), 2) as payment_conversion_rate,
        round(ps.payment_amount / payment_conversion_rate, 2) as payment_amount_usd,
        round(ps.payment_amount_due / payment_conversion_rate, 2) as payment_amount_due_usd,
        round(ps.reconciled_amount / payment_conversion_rate, 2) as reconciled_amount_usd,
        round(ps.fx_exchange_fee_payment_currency / payment_conversion_rate, 2) as fx_exchange_fee_usd,
        coalesce(pa.amount, 0) as payment_adjustment_amount,
        round(payment_adjustment_amount / payment_conversion_rate, 2) as payment_adjustment_amount_usd,

        -- Booleans
        pti.is_org_to_be_allocated_since_2024,

        -- Dates

        -- Timestamps
        ps._fivetran_synced,
        ps.due_date,
        ps.updated_at,
        ps.cancelled_at,
        ps.money_received_at,
        ps.processing_at,
        ps.created_at,
        ps.payment_approved_at,
        ps.paid_at

        -- Semi-structured data

        -- Other
    from {{ ref('stg_deel_client_payments__payment_statements') }} as ps
        left join conversion as fx
            on
                ps.payment_currency = fx.to_currency
                and coalesce(ps.paid_at, ps.updated_at)::date = fx.conversion_date
        left join {{ ref('stg_deel_public__payment_adjustment') }} as pa
            on ps.payment_statement_id = pa.originating_invoice_id
        left join payments_transaction_info as pti
            on ps.organization_id = pti.organization_id
)

select *
from final
