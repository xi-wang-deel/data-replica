-- stg_hofy_s3__purchase_orders.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy']
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_purchase_orders') }}

),

final as (

    select
        "approved_at" as approved_at,
        "created_at" as created_at,
        "declined_at" as declined_at,
        "delivery_time" as delivery_time,
        "estimated_receive_on" as estimated_receive_on,
        "handling_cost_amount" as handling_cost_amount,
        "handling_cost_amount_gbp" as handling_cost_amount_gbp,
        "handling_cost_amount_usd" as handling_cost_amount_usd,
        "handling_cost_currency" as handling_cost_currency,
        "has_at_least_one_device" as has_at_least_one_device,
        "hofy_subsidiary_id" as hofy_subsidiary_id,
        "hofy_subsidiary_name" as hofy_subsidiary_name,
        "id" as id,
        "is_dropship" as is_dropship,
        "is_main_hofy_warehouse" as is_main_hofy_warehouse,
        "is_warehouse_in_core_country" as is_warehouse_in_core_country,
        "ordered_on" as ordered_on,
        "pending_receipt_on" as pending_receipt_on,
        "processing_time" as processing_time,
        "purchase_order_reference" as purchase_order_reference,
        "shipment_booked_on" as shipment_booked_on,
        "shipment_completed_on" as shipment_completed_on,
        "shipment_from_type" as shipment_from_type,
        "shipment_to_type" as shipment_to_type,
        "shipment_type" as shipment_type,
        "shipment_with_courier_on" as shipment_with_courier_on,
        "status" as status,
        "supplier_billing_country_code" as supplier_billing_country_code,
        "supplier_billing_country_name" as supplier_billing_country_name,
        "supplier_id" as supplier_id,
        "supplier_name" as supplier_name,
        "supplier_name_top_20" as supplier_name_top_20,
        "to_warehouse_id" as to_warehouse_id,
        "total_net_price_amount" as total_net_price_amount,
        "total_net_price_amount_gbp" as total_net_price_amount_gbp,
        "total_net_price_amount_usd" as total_net_price_amount_usd,
        "total_net_price_currency" as total_net_price_currency,
        "warehouse_country_code" as warehouse_country_code,
        "warehouse_country_name" as warehouse_country_name,
        "warehouse_country_region" as warehouse_country_region,
        "warehouse_name" as warehouse_name

    from source

)

select * from final
