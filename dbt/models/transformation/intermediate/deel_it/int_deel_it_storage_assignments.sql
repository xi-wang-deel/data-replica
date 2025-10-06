-- int_deel_it_storage_assignments

{{
  config(
    materialized = 'view',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_storage_assignments as (

    select
        storage_assignment_id,
        status,
        item_id,
        management_contract_id,
        organization_id,
        warehouse_id,
        collection_assignment_id,
        delivery_assignment_id,
        collection_pending_at,
        collection_cancelled_at,
        collection_with_courier_on,
        at_warehouse_on,
        delivery_pending_at,
        delivery_with_courier_on,
        delivered_on,
        row_number() over (
            partition by item_id
            order by coalesce(collection_pending_at, delivery_pending_at)
        ) as idx_item_storage_assignment
    from {{ ref('stg_deel_it_public__storage_assignments') }}

)

select * from raw_storage_assignments
