-- stg_deel_public__payment_child_invoices.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['root_invoice_id', 'child_invoice_id']) }} as payment_child_invoice_id,
        cast(root_invoice_id as int) as root_invoice_id,
        cast(child_invoice_id as int) as child_invoice_id,

        -- Strings
        cast(currency as varchar(4)) as currency,

        -- Numerics
        cast(amount as number(12,2)) as amount

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
    from {{ source('deel_public', 'payment_child_invoices') }}
)

select *
from final
