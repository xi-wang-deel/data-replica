-- reconciliation_revenue_parent_invoices

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        reconciliation_id,
        ns_journal_entry_id,
        ns_account_number,
        invoice_id,
        -- Strings
        external_id_prefix,
        source,
        match_case_description,
        ns_account_name,
        ns_account_description,
        fintech_invoice_payment_status,
        client_payment_invoice_type,
        payin_rev_stream,
        -- Numerics
        payin_rev_amount_lc,
        ns_lc_amount,
        diff_lc,
        payin_rev_amount_usd,
        ns_usd_amount,
        diff_usd,
        fintech_revenue_usd,
        parent_child_amount_diff,
        -- Booleans
        reconciliation_exists_in_tms,
        is_amount_consistent_usd,
        is_amount_close_match_usd,
        is_amount_consistent_lc,
        is_amount_close_match_lc,
        has_multiple_invoice_type,
        -- Dates
        -- Timestamps
        invoice_paid_at,
        ns_transaction_date,
        ns_posting_date,
        tms_transaction_created_at,
        -- Semi-structured data
        invoice_id_array,
        invoice_status,
        reconciliation_id_array

    from {{ ref('int_netsuite_reconciliation_revenue_parent_invoices') }}
)

select *
from final
