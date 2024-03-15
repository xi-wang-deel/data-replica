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
            '[10048953,	2134710,	2134716,	2134732,	2351790,	'
            || '2351793,	2351798,	2731805,	2848280,	3335029,	'
            || '3565436,	3746633,	4337161,	4437141,	4734311,	'
            || '4734335,	4734450,	4843536,	5143107,	5578623,	'
            || '5578678,	5578690,	5740964,	5813868,	5814442,	'
            || '5814774,	6001041,	6061217,	6185055,	6221099,	'
            || '6221132,	6221332,	7775040,	8124825]'
        ))) as a
        left join
            table(flatten(input => parse_json(
                '[99888421,	10000001,	10000001,	10000001,	5000374,	'
                || '5000374,	5000374,	14070643,	65411869,	50033742,	'
                || '50033742,	50033742,	50033742,	50033742,	50033742,	'
                || '50033742,	75448619,	31366418,	57082065,	50033742,	'
                || '57082065,	65532109,	9196114,	57082065,	57082065,	'
                || '65532109,	57082065,	50033742,	50033742,	50033742,	'
                || '65411869,	57082065,	57082065,	57082065]'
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
        transactions.direction,
        iff(transactions.direction = 'OUTGOING', -1, 1) as direction_multiplier,
        iff(reconciliations.deel_platform_type = 'Invoice', reconciliations.deel_platform_id, payment_transaction.invoice_id) as invoice_id,
        reconciliations.deel_platform_type,
        transactions.fee as transactions_fees,
        transactions.fee * transactions.usd_amount / transactions.amount as transactions_fees_usd,
        /*
        pay-in outgoing transactions are refunds done in USD.
        we're using the counter party amount to get the LC refunded amount, so we're able to compute the net amount in LC
         */
        iff(transactions.direction = 'OUTGOING', transactions.counter_party_amount, transactions.amount) * direction_multiplier as transaction_amount,
        iff(
            transactions.direction = 'OUTGOING',
            transaction_amount * base_invoices.payment_amount_usd / base_invoices.payment_amount,
            transactions.usd_amount)
            as transaction_usd_amount,
        iff(transactions.direction = 'OUTGOING', transactions.counter_party_currency, transactions.currency) as transaction_currency,
        base_invoices.payment_amount as invoice_payment_amount,
        base_invoices.payment_amount_usd as invoice_payment_amount_usd,
        transactions.provider,
        reconciliations.reconciled_at,
        base_invoices.currency as invoice_currency,
        coalesce(transaction_currency = base_invoices.currency, false) as is_currency_consistent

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
    reconciled_at
    -- Timestamps
    -- Semi-structured data

from final
