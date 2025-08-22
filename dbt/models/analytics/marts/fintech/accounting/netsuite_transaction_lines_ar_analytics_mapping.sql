-- netsuite_transaction_lines_ar_analytics_mapping

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

select
    unique_key,
    invoice_id,
    transaction_line_invoice_id,
    journal_entry_id,
    transaction_id,
    reconciliation_id,
    external_id,
    analytics_ns_mapping,
    memo,
    amount_lc,
    amount_usd,
    posting_date,
    transaction_created_at,
    reversal_date

from {{ ref('int_netsuite_transaction_lines_ar_analytics_mapping') }}
