-- stg_deel_public__invoicing_service_invoices.sql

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
        backend_invoice_id as invoice_id,
        invoicing_invoice_id as invoicing_service_invoice_id,

        -- Strings

        -- Numerics

        -- Booleans
        created_via_interface as is_created_via_interface,
        issued_via_interface as is_issued_via_interface,

        -- Dates

        -- Timestamps
        _fivetran_synced::timestamp as _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_public', 'invoicing_service_invoices') }}
    where _fivetran_deleted = false
)

select *
from final
