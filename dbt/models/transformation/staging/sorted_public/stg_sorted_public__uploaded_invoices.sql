-- stg_sorted_public__uploaded_invoices.sql

{{
  config(
    materialized = 'view',
    schema = 'sorted_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as uploaded_invoice_id,
        business_id,
        invoice_number,
        recipient_tax_id,
        -- Strings
        recipient_name,
        recipient_billing_address,
        invoice_type,
        description,
        attachment_filename,
        -- Numerics
        currency,
        total_amount,
        tax_amount,
        tax_rate,
        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        issued_at,
        updated_at,
        _fivetran_synced,
        paid_at
    -- Semi-structured data

    from {{ source('sorted_public', 'uploaded_invoices') }}
)

select *
from final
