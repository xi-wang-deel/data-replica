-- int_reconciliation_invoices.sql

{{
  config(
    materialized = 'table',
    unique_key = 'reconciliation_invoice_id',
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with payment_transaction_hardcoded as (
    /*
    The product team (payments) has yet to prioritize the development of the feature that will allow this relationship
    The current application does not allow many currencies relationship with invoices, this is why it's been hardcoded
    Youssef is the owner of this CTE in case of any issues
     */
    select
        a.value as invoice_id,
        b.value as payment_transaction_id
    from
        table(flatten(input => parse_json(
            '[5813868, 6221099, 3335029, 4337161, 4437141, '
            || '        4734450, 4734311, 4734335, 5143107, 5814442, '
            || '        4843536, 2134732, 2134716, 2134710, 2351790, '
            || '        2351793, 2351798]'
        ))) as a
        left join
            table(flatten(input => parse_json(
                '[50033742, 50033742, 57082065, 57082065, 57082065, '
                || '        57082065, 57082065, 57082065, 57082065, 57082065, '
                || '        31366418, 10000001, 10000001, 10000001, 5000374, '
                || '        5000374, 5000374]'
            ))) as b
            on
                a.index = b.index
),

payment_transaction as (
    select
        invoice_id,
        payments_transaction_id as payment_transaction_id
    from
        {{ ref('stg_deel_public__invoice_payments_transactions') }}

    union all

    select
        invoice_id,
        payment_transaction_id
    from payment_transaction_hardcoded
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
    {{ dbt_utils.generate_surrogate_key(['deel_platform_id','financial_account_id','invoice_id', 'reconciliation_id']) }}
        as reconciliation_invoice_id,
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
