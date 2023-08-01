-- stg_deel_invoicing__line_item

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
        id as line_item_id,
        invoice_id,

        -- Strings
        item_type,
        unit_type,
        tax_type,
        item_description,


        -- Numerics
        tax_amount,
        quantity,
        tax_rate,
        total,
        sub_total,
        price_per_unit,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_invoicing', 'line_item') }}
    where _fivetran_deleted = false
)

select *
from final
