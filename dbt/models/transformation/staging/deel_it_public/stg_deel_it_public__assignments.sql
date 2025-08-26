-- stg_deel_it_public__assignments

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
        'ASN-' || upper(left(id, 8)) as public_id,
        type as assignment_type,
        created_at,
        rental_contract_id,
        original_rental_contract_id,
        delivery_pending_at,
        item_id,
        user_id,
        status,
        status_updated_at,
        is_store_and_reuse_collection,
        is_store_and_reuse_delivery,
        collection_reason,
        exception as assignment_exception,
        variant_id,
        delivery_shipment_id,
        collection_shipment_id,
        delivery_address_id,
        contract_id,
        update_otd_reason,
        latest_delivery_on,
        is_on_hold
    from {{ source('deelit_public_stream', 'assignments') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
