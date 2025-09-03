-- stg_deel_it_public__storage_assignments

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id as storage_assignment_id,
        status,
        item_id,
        management_contract_id,
        organization_id,
        warehouse_id,
        collection_assignment_id,
        delivery_assignment_id,
        cast(collection_pending_at as timestamp) as collection_pending_at,
        cast(collection_cancelled_at as timestamp) as collection_cancelled_at,
        cast(collection_with_courier_on as date) as collection_with_courier_on,
        cast(at_warehouse_on as date) as at_warehouse_on,
        cast(delivery_pending_at as timestamp) as delivery_pending_at,
        cast(delivery_with_courier_on as date) as delivery_with_courier_on,
        cast(delivered_on as date) as delivered_on

    from {{ source('deelit_public_stream', 'storage_assignments') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select * from final
