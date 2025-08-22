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
    amount_lc,
    amount_usd,
    posting_date,
    analytics_ns_mapping
from {{ ref('int_netsuite_transaction_lines_ar_analytics_mapping') }}
