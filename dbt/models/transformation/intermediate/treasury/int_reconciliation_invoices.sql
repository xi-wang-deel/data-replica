-- int_reconciliation_invoices.sql

{{
  config(
    materialized = 'table',
    unique_key = 'reconciliation_invoice_id',
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with payment_transaction as (
    select
        payment_transactions.payment_transaction_id as payment_transaction_id,
        base_invoices.invoice_id as invoice_id
    from
        {{ ref('base_payment_transactions') }} as payment_transactions
        left join {{ ref('stg_deel_public__invoice_payments_transactions') }} as invoice_payments_transactions
            on (invoice_payments_transactions.payments_transaction_id) = (payment_transactions.payment_transaction_id)
        left join {{ ref('base_invoices') }} as base_invoices
            on (invoice_payments_transactions.invoice_id) = (base_invoices.invoice_id)
),

final as (
    select
        reconciliations.deel_platform_id,
        transactions.financial_account_id,
        transactions.financial_transaction_id,
        reconciliations.reconciliation_id,
        reconciliations.netsuite_journal_entry_id,
        iff(reconciliations.deel_platform_type = 'Invoice', reconciliations.deel_platform_id, payment_transaction.invoice_id) as invoice_id,
        reconciliations.deel_platform_type,
        transactions.fee as transactions_fees,
        transactions.amount as transaction_amount,
        transactions.usd_amount as transaction_usd_amount,
        base_invoices.payment_amount as invoice_payment_amount

    from {{ ref('stg_deel_treasury__reconciliations') }} as reconciliations
        left join {{ ref('stg_deel_treasury__financial_transactions') }} as transactions
            on reconciliations.reconciliation_id = transactions.reconciliation_id
        left join payment_transaction
            on
                reconciliations.deel_platform_id = payment_transaction.payment_transaction_id
                and reconciliations.deel_platform_type in ('InvoicePaymentTransaction')
        left join {{ ref('base_invoices') }} as base_invoices
            on
                iff(reconciliations.deel_platform_type = 'Invoice', reconciliations.deel_platform_id, payment_transaction.invoice_id)
                = base_invoices.invoice_id
    where
        transactions.direction = 'INCOMING'
        and reconciliations.deel_platform_type in ('Invoice', 'InvoicePaymentTransaction')
)

select
    -- IDs
    {{ dbt_utils.generate_surrogate_key(['deel_platform_id','financial_account_id','invoice_id', 'reconciliation_id']) }} as reconciliation_invoice_id,
    deel_platform_id,
    financial_account_id,
    financial_transaction_id,
    invoice_id,
    netsuite_journal_entry_id,
    reconciliation_id,
    -- Strings
    deel_platform_type,
    -- Numerics
    transactions_fees,
    transaction_amount,
    transaction_usd_amount,
    invoice_payment_amount
    -- Booleans
    -- Dates
    -- Timestamps
    -- Semi-structured data

from final
