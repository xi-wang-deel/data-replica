--int_external_invoices.sql

{{
  config(
    materialized = 'table',
    schema = 'payments',
    tags = ['hourly']
  )
}}

with generated_invoices as (
    select
        invoice_id,
        invoice_number_override as invoice_number,
        null as business_id,
        issuer_vat_id,
        issuer_id,
        issuer_tax_id,
        recipient_tax_id,
        'generated_invoice' as external_invoice_type,
        null as tax_rate,
        tax_amount,
        footer,
        null as attachment_filename,
        description,
        language,
        issuer_email,
        currency,
        issuer_phone,
        payment_method,
        null as invoice_type,
        null as recipient_billing_address,
        issuer_name,
        use_case,
        filename,
        recipient_name,
        org_company_name,
        recipient_email,
        amount_remaining,
        total as total_amount,
        amount_due,
        sub_total,
        sequencing_index,
        is_paid,
        has_become_deel_client,
        has_become_sf_lead,
        is_non_closed_sf_qualified_lead,
        has_marketing_interaction_but_not_deel_client,
        due_date,
        null as paid_at,
        created_at,
        updated_at,
        voided_at,
        issued_at
    from {{ ref('int_deel_invoicing__invoice') }}
    where
        use_case = 'external_contractor_invoice'
        and invoice_number_override like 'EINV-%'
),

uploaded_invoice as (
    select
        uploaded_invoice_id as invoice_id,
        invoice_number,
        business_id,
        null as issuer_vat_id,
        null as issuer_id,
        null as issuer_tax_id,
        recipient_tax_id,
        'uploaded_invoice' as external_invoice_type,
        tax_rate,
        tax_amount,
        null as footer,
        attachment_filename,
        description,
        null as language,
        null as issuer_email,
        currency,
        null as issuer_phone,
        null as payment_method,
        invoice_type,
        recipient_billing_address,
        null as issuer_name,
        null as use_case,
        null as filename,
        recipient_name,
        null as org_company_name,
        null as recipient_email,
        null as amount_remaining,
        total_amount,
        null as amount_due,
        null as sub_total,
        null as sequencing_index,
        null as is_paid,
        null as has_become_deel_client,
        null as has_become_sf_lead,
        null as is_non_closed_sf_qualified_lead,
        null as has_marketing_interaction_but_not_deel_client,
        null as due_date,
        paid_at,
        created_at,
        updated_at,
        null as voided_at,
        issued_at
    from {{ ref('stg_sorted_public__uploaded_invoices') }}
),

unioned as (
    select *
    from generated_invoices

    union all

    select *
    from uploaded_invoice
),

final as (
    select
        -- IDs
        invoice_id,
        invoice_number,
        business_id,
        issuer_vat_id,
        issuer_id,
        issuer_tax_id,
        recipient_tax_id,
        sequencing_index,
        -- strings
        external_invoice_type,
        attachment_filename,
        description,
        language,
        issuer_email,
        issuer_phone,
        payment_method,
        invoice_type,
        recipient_billing_address,
        issuer_name,
        use_case,
        filename,
        recipient_name,
        org_company_name,
        recipient_email,
        -- numerics
        tax_rate,
        currency,
        tax_amount,
        amount_remaining,
        total_amount,
        amount_due,
        sub_total,
        -- booleans
        is_paid,
        has_become_deel_client,
        has_become_sf_lead,
        is_non_closed_sf_qualified_lead,
        has_marketing_interaction_but_not_deel_client,
        -- dates


        -- timestamps
        due_date,
        paid_at,
        created_at,
        updated_at,
        voided_at,
        issued_at,

        -- semi-structured data
        footer
    from unioned
)

select *
from final
