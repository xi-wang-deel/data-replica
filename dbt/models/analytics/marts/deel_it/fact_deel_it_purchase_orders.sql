-- fact_deel_it_purchase_orders.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with raw_purchase_orders as (

    select
        id,
        purchase_order_reference,
        purchase_order_supplier_reference,
        supplier_id,
        supplier_name,
        supplier_name_top_20,
        supplier_billing_country_code,
        supplier_billing_country_name,
        status,
        created_at,
        ordered_on,
        pending_receipt_on,
        approved_at,
        estimated_receive_on,
        handling_cost_amount,
        handling_cost_currency,
        handling_cost_amount_gbp,
        handling_cost_amount_usd,
        total_net_price_amount,
        total_net_price_currency,
        total_net_price_amount_gbp,
        total_net_price_amount_usd,
        to_warehouse_id,
        warehouse_name,
        warehouse_country_code,
        warehouse_country_name,
        warehouse_country_region,
        is_warehouse_in_core_country,
        is_main_hofy_warehouse,
        hofy_subsidiary_id,
        hofy_subsidiary_name,
        is_dropship,
        shipment_type,
        shipment_from_type,
        shipment_to_type,
        shipment_booked_on,
        shipment_with_courier_on,
        shipment_completed_on,
        processing_time,
        delivery_time
    from {{ ref('int_deel_it_purchase_orders') }}

),

purchase_order_items as (

    select
        purchase_order_id,
        parent_product_category
    from {{ ref('int_deel_it_purchase_order_items') }}

),

item_stats as (

    select
        purchase_order_id,
        sum(
            case
                when parent_product_category = 'devices'
                    then 1
                else 0
            end
        ) > 0 as has_at_least_one_device
    from purchase_order_items
    group by purchase_order_id

),

purchase_order_items_joined as (

    select
        raw_purchase_orders.*,
        item_stats.has_at_least_one_device
    from raw_purchase_orders
        left join item_stats
            on raw_purchase_orders.id = item_stats.purchase_order_id

),

final as (

    select

        -- ids
        hofy_subsidiary_id,
        id,
        supplier_id,
        to_warehouse_id,

        -- strings
        handling_cost_currency,
        hofy_subsidiary_name,
        purchase_order_reference,
        shipment_from_type,
        shipment_to_type,
        shipment_type,
        status,
        supplier_billing_country_code,
        supplier_billing_country_name,
        supplier_name,
        supplier_name_top_20,
        total_net_price_currency,
        warehouse_country_code,
        warehouse_country_name,
        warehouse_country_region,
        warehouse_name,

        -- numerics
        handling_cost_amount,
        handling_cost_amount_gbp,
        handling_cost_amount_usd,
        processing_time,
        total_net_price_amount,
        total_net_price_amount_gbp,
        total_net_price_amount_usd,

        -- booleans
        has_at_least_one_device,
        is_dropship,
        is_main_hofy_warehouse,
        is_warehouse_in_core_country,

        -- dates
        approved_at,
        created_at,
        delivery_time,
        estimated_receive_on,
        ordered_on,
        pending_receipt_on,
        shipment_booked_on,
        shipment_completed_on,
        shipment_with_courier_on

    from purchase_order_items_joined

)

select * from final
