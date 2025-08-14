-- stg_deel_it_public__purchase_order_items

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        variant_id,
        purchase_order_id,
        unit_price_amount,
        unit_price_currency,
        quantity,
        billed_quantity,
        received_quantity,
        price_amount,
        price_currency,
        warranty,
        receipt_status
    from {{ source('deelit_public_stream', 'purchase_order_items') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
