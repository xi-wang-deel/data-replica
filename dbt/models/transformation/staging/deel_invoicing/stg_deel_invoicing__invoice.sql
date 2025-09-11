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
        amount_remaining::number as amount_remaining,
        total::number as total,
        amount_due::number as amount_due,
        sub_total::number as sub_total,
        sequencing_index::number as sequencing_index,

        -- Booleans
        paid,

        -- Dates
        due_date::timestamp_tz as due_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        voided_on::timestamp_tz as voided_at,
        issued_on::timestamp_tz as issued_at,

        -- Semi-structured data
        parse_json(issuer_billing_address::varchar) as issuer_billing_address,
        parse_json(recipient_billing_address::varchar) as recipient_billing_address

    from {{ source('deel_invoicing_stream', 'invoice') }}
    where "_meta/op" != 'd'
)

select *
from final
