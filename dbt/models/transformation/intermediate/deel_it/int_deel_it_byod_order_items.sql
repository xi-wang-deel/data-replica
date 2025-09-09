-- int_deel_it_byod_order_items

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_byod_order_items as (

    select
        byod_order_item_id,
        byod_order_id,
        variant_id,
        created_at,
        updated_at,
        grace_period_in_months,
        expected_quantity,
        received_quantity,
        storage_fee_amount,
        storage_fee_currency,
        unit_purchase_price_amount,
        unit_purchase_price_currency
    from {{ ref('stg_deel_it_public__byod_order_items') }}

),

byod_orders as (

    select
        byod_order_id,
        byod_order_public_id,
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
    from {{ ref('stg_deel_it_public__byod_orders') }}

),

organizations as (

    select
        id as organization_id,
        name as organization_name,
        deel_uuid,
        deel_it_ready,
        deel_last_updated_at,
        organization_type,
        status as organization_status
    from {{ ref('stg_deel_it_public__organizations') }}

),

warehouses as (

    select
        warehouse_id,
        warehouse_name,
        warehouse_country_code,
        warehouse_country_name,
        warehouse_country_region,
        is_warehouse_in_core_country,
        is_main_hofy_warehouse
    from {{ ref('int_deel_it_warehouses') }}

),

variants as (

    select
        id,
        sku,
        style as variant_style,
        product_id,
        os
    from {{ ref('stg_deel_it_public__variants') }}

),

products as (

    select
        id as product_id,
        name as product_name,
        brand as product_brand,
        category as product_category
    from {{ ref('stg_deel_it_public__products') }}

),

final as (

    select
        raw_byod_order_items.byod_order_item_id,
        raw_byod_order_items.byod_order_id,
        raw_byod_order_items.storage_fee_amount,
        raw_byod_order_items.storage_fee_currency,
        raw_byod_order_items.unit_purchase_price_amount,
        raw_byod_order_items.unit_purchase_price_currency,
        raw_byod_order_items.grace_period_in_months,
        raw_byod_order_items.expected_quantity,
        raw_byod_order_items.received_quantity,
        (
            raw_byod_order_items.expected_quantity
            - raw_byod_order_items.received_quantity
        ) as outstanding_quantity,
        byod_orders.order_reference,
        byod_orders.byod_order_public_id,
        byod_orders.status,
        byod_orders.created_at,
        byod_orders.completed_at,
        byod_orders.updated_at,
        byod_orders.estimated_receive_on,
        byod_orders.partially_received_at,
        byod_orders.with_courier_at,
        byod_orders.courier_reference,
        byod_orders.tracking_link,
        raw_byod_order_items.variant_id,
        variants.sku,
        variants.os,
        variants.variant_style,
        products.product_name,
        products.product_brand,
        products.product_category,
        byod_orders.to_warehouse_id as warehouse_id,
        warehouses.warehouse_name,
        warehouses.warehouse_country_code,
        warehouses.warehouse_country_name,
        warehouses.warehouse_country_region,
        warehouses.is_warehouse_in_core_country,
        warehouses.is_main_hofy_warehouse,
        byod_orders.organization_id,
        organizations.organization_name,
        organizations.deel_uuid,
        organizations.deel_it_ready,
        organizations.deel_last_updated_at,
        organizations.organization_type,
        organizations.organization_status
    from raw_byod_order_items
        left join byod_orders
            on byod_orders.byod_order_id = raw_byod_order_items.byod_order_id
        left join warehouses
            on byod_orders.to_warehouse_id = warehouses.warehouse_id
        left join variants
            on variants.id = raw_byod_order_items.variant_id
        inner join products
            on products.product_id = variants.product_id
        left join organizations
            on byod_orders.organization_id = organizations.organization_id

)

select *
from final
