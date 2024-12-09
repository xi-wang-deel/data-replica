-- stg_deel_payments__invoice_category

{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs

        -- Strings
        invoice_type,
        invoice_category

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
    from {{ ref('invoice_category') }}
)

select *
from final
