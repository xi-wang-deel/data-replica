-- int_payment_child_invoices.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payment_child_invoice_id',
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        payment_child_invoice_id,
        root_invoice_id,
        child_invoice_id,

        -- Strings
        currency,

        -- Numerics
        amount

        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data
    from {{ ref('stg_deel_public__payment_child_invoices') }}
)

select *
from final
