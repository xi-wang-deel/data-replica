-- ar_shield_analytics_invoice_issuance

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

select
    -- Unique Key
    unique_key,

    --IDs
    invoice_id,

    --Strings
    analytics_ns_mapping,
    match_case_description,

    --Numerics
    amount_lc,
    amount_usd,
    diff_lc,
    diff_usd,

    --Booleans

    --Dates
    posting_date

    --Timestamps

    --Semi-structured data

from {{ ref('int_ar_shield_analytics_invoice_issuance') }}
