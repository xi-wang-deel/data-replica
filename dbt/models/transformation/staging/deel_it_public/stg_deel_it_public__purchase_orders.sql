-- stg_deel_it_public__purchase_orders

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
        created_at,
        updated_at,
        ordered_on,
        approved_at,
        supplier_id,
        status,
        total_net_price_amount,
        total_net_price_currency,
        total_tax_amount,
        total_tax_currency,
        total_price_currency,
        total_price_amount,
        handling_cost_amount,
        handling_cost_currency,
        to_address_id,
        to_warehouse_id,
        hofy_subsidiary_id,
        is_dropship,
        purchase_order_reference,
        pending_receipt_on,
        pending_billing_at,
        estimated_receive_on,
        purchase_order_supplier_reference
    from {{ source('deelit_public_stream', 'purchase_orders') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
