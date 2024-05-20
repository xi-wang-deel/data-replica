-- fact_invoices_payment_cycles.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'invoices',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        -- IDs
        unique_key,
        invoice_id,
        payment_cycle_id

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
    from {{ ref('stg_deel_public__invoices_payment_cycles') }}
)

select *
from final
