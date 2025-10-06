-- dim_uploaded_invoices.sql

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
        uploaded_invoice_id,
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

    from {{ ref('stg_sorted_public__uploaded_invoices') }}

)

select *
from final
