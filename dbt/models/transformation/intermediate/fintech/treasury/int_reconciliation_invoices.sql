-- int_reconciliation_invoices.sql

{{
  config(
    materialized = 'table',
    unique_key = 'reconciliation_invoice_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with payment_transaction as (
    select distinct
        invoice_id,
        payments_transaction_id as payment_transaction_id
    from
        {{ ref('stg_deel_public__invoice_payments_transactions') }}
),

base_invoices as (
    {{ dbt_utils.union_relations(
        [ ref('int_child_invoices'),
        ref('int_payment_statements'),
        ref('int_credit_notes'),
        ref('int_refund_statements')]
    ) }}
),

final as (
    select
        reconciliations.deel_platform_id,
        transactions.financial_account_id,
        transactions.financial_transaction_id,
        reconciliations.reconciliation_id,
        reconciliations.netsuite_journal_entry_id,
        transactions.direction,
        transactions.created_at as transaction_created_at,
        iff(transactions.direction = 'OUTGOING', -1, 1) as direction_multiplier,
        iff(reconciliations.deel_platform_type = 'Invoice', reconciliations.deel_platform_id, payment_transaction.invoice_id) as invoice_id,
        reconciliations.deel_platform_type,
        transactions.fee as transactions_fees,
        transactions.fee * transactions.usd_amount / transactions.amount as transactions_fees_usd,
        /*
        pay-in outgoing transactions are refunds done in USD.
        we're using the counter party amount to get the LC refunded amount, so we're able to compute the net amount in LC
         */
        iff(transactions.direction = 'OUTGOING', transactions.counter_party_currency, transactions.currency) as transaction_currency,
        iff(transactions.direction = 'OUTGOING', transactions.counter_party_amount, transactions.amount) * direction_multiplier as transaction_amount,
        case
            when transactions.direction = 'OUTGOING' and transaction_currency = 'USD' then transaction_amount
            when transactions.direction = 'OUTGOING' then transaction_amount * base_invoices.payment_amount_usd / base_invoices.payment_amount
            else transactions.usd_amount
        end as transaction_usd_amount,
        base_invoices.payment_amount as invoice_payment_amount,
        base_invoices.payment_amount_usd as invoice_payment_amount_usd,
        transactions.provider,
        reconciliations.reconciled_at,
        base_invoices.currency as invoice_currency,
        coalesce(transaction_currency = base_invoices.currency, false) as is_currency_consistent

    from {{ ref('int_treasury_transactions') }} as transactions
        left join {{ ref('int_treasury_reconciliations') }} as reconciliations
            on transactions.reconciliation_id = reconciliations.reconciliation_id
        left join payment_transaction
            on
                reconciliations.deel_platform_id = payment_transaction.payment_transaction_id
                and reconciliations.deel_platform_type in ('InvoicePaymentTransaction')
        left join base_invoices
            on
                iff(reconciliations.deel_platform_type = 'Invoice', reconciliations.deel_platform_id, payment_transaction.invoice_id)
                = base_invoices.invoice_id
    where
        transactions.direction in ('INCOMING', 'OUTGOING')
        and reconciliations.deel_platform_type in ('Invoice', 'InvoicePaymentTransaction')
)

select
    -- IDs
    {{ dbt_utils.generate_surrogate_key(['financial_transaction_id', 'deel_platform_id','financial_account_id','invoice_id', 'reconciliation_id']) }}
        as reconciliation_invoice_id,
    deel_platform_id,
    financial_account_id,
    financial_transaction_id,
    invoice_id,
    netsuite_journal_entry_id,
    reconciliation_id,
    -- Strings
    deel_platform_type,
    direction,
    provider,
    transaction_currency,
    invoice_currency,
    -- Numerics
    transactions_fees,
    transactions_fees_usd,
    transaction_amount,
    transaction_usd_amount,
    invoice_payment_amount,
    invoice_payment_amount_usd,
    -- Booleans
    is_currency_consistent,
    -- Dates
    -- Timestamps
    transaction_created_at,
    reconciled_at
    -- Semi-structured data

from final
