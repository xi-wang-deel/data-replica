-- int_deel_it_item_initial_warehouse

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

/*
Compute the properties of an items initial warehouse. We define this as the
warehouse in which is was located before it was sent to a customer for the first
time.

We prefer to take data in the following sequence:
1. From the item_events table, the first time we see the items state contain
a warehouse id. However not every item gets a row straight away so we cannot
assume this is always populated.
2. If we don't have an item event at the warehouse, we look for the first
outbound shipment containing the item and use the origin warehouse.
3. If we don't have (2) then the item could be brand new and still at the
warehouse, in which case we fall back to stg_deel_it_public__items.assigned_warehouse_id
*/

with items as (

    select
        id as item_id,
        assigned_warehouse_id
    from {{ ref('stg_deel_it_public__items') }}

),

item_inventory_daily as (

    select
        item_id,
        date_day,
        assigned_warehouse_id,
        row_number() over (
            partition by item_id
            order by date_day
        ) as idx_first_assigned_warehouse
    from {{ ref('int_deel_it_item_inventory_daily') }}
    where assigned_warehouse_id is not null

),

item_inventory_first_day_at_warehouse as (

    select
        item_id,
        assigned_warehouse_id as warehouse_id
    from item_inventory_daily
    where idx_first_assigned_warehouse = 1

),

first_item_shipment_ids as (

    select
        item_id,
        delivery_shipment_id
    from {{ ref('int_deel_it_assignments') }}
    where idx_item_shipments = 1

),

shipments as (

    select
        id,
        from_warehouse_id as warehouse_id
    from {{ ref('int_deel_it_shipments') }}

),

item_first_shipments as (

    select
        first_item_shipment_ids.item_id,
        shipments.warehouse_id
    from first_item_shipment_ids
        inner join shipments
            on first_item_shipment_ids.delivery_shipment_id = shipments.id

),

initial_warehouse_ids as (

    select
        items.item_id,
        coalesce(
            item_inventory_first_day_at_warehouse.warehouse_id,
            item_first_shipments.warehouse_id,
            items.assigned_warehouse_id
        ) as initial_warehouse_id
    from items
        left join item_inventory_first_day_at_warehouse
            on items.item_id = item_inventory_first_day_at_warehouse.item_id
        left join item_first_shipments
            on items.item_id = item_first_shipments.item_id

),

warehouses as (

    select
        warehouse_id,
        warehouse_name
    from {{ ref('int_deel_it_warehouses') }}

),

final as (

    select
        initial_warehouse_ids.item_id,
        initial_warehouse_ids.initial_warehouse_id,
        warehouses.warehouse_name as initial_warehouse_name
    from initial_warehouse_ids
        inner join warehouses
            on initial_warehouse_ids.initial_warehouse_id = warehouses.warehouse_id

)

select * from final
