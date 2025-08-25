-- stg_deel_it_public__shipments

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
        'SHP-' || upper(left(id, 8)) as public_id,
        created_at,
        booked_on,
        scheduled_on,
        with_courier_on,
        latest_with_courier_on,
        completed_on,
        estimate_start_on,
        estimate_end_on,
        backorder_on,
        purchase_order_id,
        estimated_availability_start_on,
        estimated_availability_end_on,
        status,
        from_user_id,
        from_address_id,
        to_user_id,
        to_address_id,
        shipment_class,
        courier,
        courier_reference,
        from_location as from_type,
        to_location as to_type,
        from_warehouse_id,
        to_warehouse_id,
        updated_at,
        cast(updated_at as date) as updated_date,
        tracking_link,
        assigned_user_id
    from {{ source('deelit_public_stream', 'shipments') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
