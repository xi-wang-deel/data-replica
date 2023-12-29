-- fact_payment_statement_fx_fees_comparisons.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_client_payments',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with final as (
    select
        -- IDs
        comparison_id,
        invoice_id,

        -- Strings
        fx_config_key,

        -- Numerics
        standard_exchange_fee,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data
    from {{ ref('stg_deel_client_payments__payment_statement_fx_fees_comparisons') }}
)

select *
from final
