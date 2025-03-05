--dim_external_invoices.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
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
    from {{ ref('int_external_invoices') }}
)

select *
from final
