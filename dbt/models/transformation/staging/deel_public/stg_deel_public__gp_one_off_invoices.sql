-- stg_deel_public__gp_one_off_invoices.sql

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
        id as gp_one_off_invoice_id,
        invoice_id,
        -- Strings
        reason
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data

    from {{ source('deel_public', 'gp_one_off_invoices') }}
    where _fivetran_deleted = false
)

select *
from final
