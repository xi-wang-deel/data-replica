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
        tax_amount::number as tax_amount,
        quantity::number as quantity,
        tax_rate::number as tax_rate,
        total::number as total,
        sub_total::number as sub_total,
        price_per_unit::number as price_per_unit,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_invoicing_stream', 'line_item') }}
    where "_meta/op" != 'd'
)

select *
from final
