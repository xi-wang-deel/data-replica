{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
    -- IDs
    {{ dbt_utils.surrogate_key(['root_invoice_id', 'child_invoice_id']) }} as payment_child_invoice_id,
    root_invoice_id::int as root_invoice_id,
    child_invoice_id::int as child_invoice_id,

    -- Strings
    currency::varchar(4) as currency,

    -- Numerics
    amount::number(12,2) as amount

    -- Booleans

    -- Dates

    -- Timestamps

    -- Semi-structured data
from {{ source('deel_public', 'payment_child_invoices') }}
