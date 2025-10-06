-- stg_deel_it_public__byod_orders

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
    
        id as byod_order_id,
        concat('BYO-', upper(LEFT(id::varchar, 8))) as byod_order_public_id,
        order_reference,
        organization_id,
        status,
        from_country,
        to_warehouse_id,
        created_at,
        updated_at,
        completed_at,
        estimated_receive_on,
        partially_received_at,
        with_courier_at,
        courier_reference,
        tracking_link

    from {{ source('deelit_public_stream', 'byod_orders') }}
    where "_meta/op" != 'd'

)

select *
from final
