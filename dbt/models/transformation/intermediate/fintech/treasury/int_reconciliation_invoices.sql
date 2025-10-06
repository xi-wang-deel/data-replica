-- int_reconciliation_invoices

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
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_payment_statements'),
        ref('int_credit_notes'),
        ref('int_refund_statements')
    ]) }}
),

int_invoice_payments_allocation as ( /*get unique relationship between financial_transaction_id and invoice_id*/
    select distinct
        financial_transaction_id,
        invoice_id
    from {{ ref('int_invoice_payments_allocation') }}
    where
        is_duplicated_ipt = false
        and is_financial_transaction_duplicated = false
        and status = 'no_issues_allocation_amount'
),

financial_transactions as (
    select
        reconciliations.deel_platform_id,
        transactions.financial_account_id,
        transactions.financial_transaction_id,
        reconciliations.reconciliation_id,
        reconciliations.netsuite_journal_entry_id,
        transactions.direction,
        transactions.created_at as transaction_created_at,
        transactions.direction = 'OUTGOING' as is_outgoing,
        iff(is_outgoing, -1, 1) as direction_multiplier,
        case
            when payments_allocation.financial_transaction_id is not null then payments_allocation.invoice_id
            when reconciliations.deel_platform_type in ('InvoicePaymentTransaction') then payment_transaction.invoice_id
            else reconciliations.deel_platform_id
        end as invoice_id,
        reconciliations.deel_platform_type,
        transactions.usd_amount as usd_amount,
        transactions.fee as transactions_fees,
        transactions.fee * transactions.usd_amount / transactions.amount as transactions_fees_usd,
        iff(is_outgoing, transactions.counter_party_currency, transactions.currency) as transaction_currency,
        iff(is_outgoing, transactions.counter_party_amount, transactions.amount) * direction_multiplier as transaction_amount,
        transactions.provider,
        reconciliations.reconciled_at,
        reconciliations.is_processed,
        iff(payments_allocation.financial_transaction_id is not null, 'platform_allocation', 'tms_only') as reconciliation_approach

    from {{ ref('int_treasury_transactions') }} as transactions
        left join {{ ref('int_treasury_reconciliations') }} as reconciliations
            on transactions.reconciliation_id = reconciliations.reconciliation_id
        left join int_invoice_payments_allocation as payments_allocation
            on transactions.financial_transaction_id = payments_allocation.financial_transaction_id
        left join payment_transaction
            on
                reconciliations.deel_platform_id = payment_transaction.payment_transaction_id
                and reconciliations.deel_platform_type in ('InvoicePaymentTransaction')
                and payments_allocation.financial_transaction_id is null
                /* If the invoice exists in the payment_allocation table,
               the IPA (Invoice Payment Allocation) is the source of truth
               for the relationship between the invoice and financial_transaction_id. */
    where
        transactions.direction in ('INCOMING', 'OUTGOING')
        and reconciliations.deel_platform_type in ('Invoice', 'InvoicePaymentTransaction')
),

final as (
    select
        ft.deel_platform_id,
        ft.financial_account_id,
        ft.financial_transaction_id,
        ft.reconciliation_id,
        ft.netsuite_journal_entry_id,
        ft.direction,
        ft.transaction_created_at,
        ft.direction_multiplier,
        ft.invoice_id,
        ft.deel_platform_type,
        ft.transactions_fees,
        ft.transactions_fees_usd,
        /*
        pay-in outgoing transactions are refunds done in USD.
        we're using the counter party amount to get the LC refunded amount, so we're able to compute the net amount in LC
         */
        ft.transaction_currency,
        ft.transaction_amount,
        case
            when ft.is_outgoing and ft.transaction_currency = 'USD' then ft.transaction_amount
            when ft.is_outgoing then ft.transaction_amount * bi.payment_amount_usd / bi.payment_amount
            else ft.usd_amount
        end as transaction_usd_amount,
        bi.payment_amount as invoice_payment_amount,
        bi.payment_amount_usd as invoice_payment_amount_usd,
        ft.provider,
        ft.reconciled_at,
        bi.currency as invoice_currency,
        coalesce(ft.transaction_currency = bi.currency, false) as is_currency_consistent,
        ft.is_processed,
        ft.reconciliation_approach
    from financial_transactions as ft
        left join base_invoices as bi
            on ft.invoice_id = bi.invoice_id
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
    reconciliation_approach,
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
    is_processed,
    -- Dates
    -- Timestamps
    transaction_created_at,
    reconciled_at
    -- Semi-structured data

from final
