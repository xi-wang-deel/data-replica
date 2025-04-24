-- int_netsuite_reconciliation_prepaid_billing_liability

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        unique_key,
        invoice_id,
        reconciliation_id,
        ns_journal_entry_id,
        ns_transaction_id,
        -- Strings
        source,
        ns_external_id_prefix,
        match_case_type,
        match_case_subtype,

        -- Numerics
        amount_usd,
        amount_lc,
        ns_amount_usd,
        ns_amount_lc,
        diff_lc,
        diff_usd,

        -- Dates
        ns_transaction_date,
        ns_posting_date,
        -- Timestamps
        tms_transaction_at,
        paid_at,
        money_received_at,
        issued_at,

        -- Semi-structured data
        ns_journal_entry_id_array,
        ns_reconciliation_id_array,
        ns_transaction_id_array

    from {{ ref('int_netsuite_reconciliation_prepaid_billing_liability_credit') }}

    union all

    select
        -- IDs
        unique_key,
        invoice_id,
        reconciliation_id,
        ns_journal_entry_id,
        ns_transaction_id,

        -- Strings
        source,
        ns_external_id_prefix,
        match_case_type,
        match_case_subtype,

        -- Numerics
        amount_usd,
        amount_lc,
        ns_amount_usd,
        ns_amount_lc,
        diff_lc,
        diff_usd,

        -- Dates
        ns_transaction_date,
        ns_posting_date,
        -- Timestamps
        tms_transaction_at,
        paid_at,
        money_received_at,
        issued_at,

        -- Semi-structured data
        ns_journal_entry_id_array,
        ns_reconciliation_id_array,
        ns_transaction_id_array

    from {{ ref('int_netsuite_reconciliation_prepaid_billing_liability_debit') }}
)

select * from final
