{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_invoicing',
    tags = ['deel_invoicing','hourly']
  )
}}


select

    -- IDs
    invoice_id,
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
    issuer_billing_address,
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
    voided_at,
    issued_at,

    -- Semi-structured data
    recipient_billing_address

from {{ ref('stg_deel_invoicing__invoice') }}
