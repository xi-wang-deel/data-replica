-- stg_deel_invoicing__invoice

{{
  config(
    materialized = 'view',
    schema = 'deel_invoicing',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as invoice_id,
        issuer_vat_id,
        issuer_id,
        issuer_tax_id,
        recipient_tax_id,

        -- Strings
        tax_amount,
        footer,
        description,
        language,
        issuer_email,
        currency,
        issuer_phone,
        payment_method,
        issuer_name,
        use_case,
        filename,
        invoice_number_override,
        recipient_name,

        -- Numerics
        amount_remaining,
        total,
        amount_due,
        sub_total,
        sequencing_index,

        -- Booleans
        paid,

        -- Dates
        due_date,

        -- Timestamps
        created_at,
        updated_at,
        voided_on as voided_at,
        issued_on as issued_at,

        -- Semi-structured data
        issuer_billing_address,
        recipient_billing_address

    from {{ source('deel_invoicing', 'invoice') }}
    where _fivetran_deleted = false
)

select *
from final
