-- reconciliation_deposits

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
        invoice_id,
        ns_journal_entry_id,
        ns_account_number,
        ns_transaction_id,

        -- Strings
        source,
        type,
        transaction_type,
        deposit_currency,
        payment_currency,
        ns_currency,
        ns_created_by_email,
        -- fullname,

        -- Numerics
        lc_amount,
        usd_amount,
        ns_lc_amount,
        ns_usd_amount,
        diff_lc,
        diff_usd,
        rn_invoice_filter,
        -- Booleans
        close_match,
        is_deposit_date_match,
        is_deposit_year_month_match,
        is_lc_amount_approximate_match,
        is_usd_amount_approximate_match,
        is_currency_match,
        -- match cases
        match_case_description,
        is_dup_invoice,
        is_dup_ns_je,

        -- Dates
        transacted_date,
        money_received_at,
        ns_posting_date,
        ns_transaction_date,
        ns_reversal_date,

        -- Timestamps

        -- Semi-structured data
        ns_transaction_lines
    from {{ ref('int_netsuite_reconciliation_deposits') }}
)

select *
from final
