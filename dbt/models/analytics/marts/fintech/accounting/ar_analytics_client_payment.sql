-- ar_analytics_client_payment

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

select
    -- Unique Key
    invoice_id,

    --IDs
    transaction_line_invoice_id,
    journal_entry_id,
    transaction_id,
    reconciliation_id,
    external_id,

    --Strings
    analytics_ns_mapping,
    match_case_description,
    transaction_line_memo,

    --Numerics
    amount_lc,
    amount_usd,
    payment_amount,
    payment_amount_usd,
    fintech_revenue,
    fintech_revenue_usd,
    deel_fee,
    deel_fee_usd,
    fintech_cost_reconciliation,
    fintech_cost_reconciliation_usd,
    outstanding_balance_payment,
    outstanding_balance_payment_usd,
    diff_lc,
    diff_usd,

    --Booleans
    is_same_year,
    is_same_quarter,

    --Dates
    posting_date,
    platform_date,
    transaction_created_at,
    reversal_date

    --Timestamps

    --Semi-structured data

from {{ ref('int_ar_analytics_client_payment') }}
