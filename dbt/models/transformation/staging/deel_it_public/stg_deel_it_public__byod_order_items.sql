-- stg_deel_it_public__byod_order_items

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        byod_order_id,
        id as byod_order_item_id,
        variant_id,

        -- Numerics
        grace_period_in_months,
        expected_quantity,
        received_quantity,
        storage_fee_amount,
        unit_purchase_price_amount,

        -- Strings
        storage_fee_currency,
        unit_purchase_price_currency,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deelit_public_stream', 'byod_order_items') }}
    where "_meta/op" != 'd'

)

select *
from final
