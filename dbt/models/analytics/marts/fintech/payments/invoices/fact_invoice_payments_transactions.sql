-- fact_invoice_payments_transactions.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        -- IDs
        invoice_payments_transaction_id,
        invoice_id,
        payments_transaction_id

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
    from {{ ref('stg_deel_public__invoice_payments_transactions') }}
)

select *
from final
