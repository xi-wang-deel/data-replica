-- stg_hofy_s3__purchase_order_items.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_purchase_order_items') }}

),

final as (

    select
        "estimated_receive_on"::date as estimated_receive_on,
        "hofy_subsidiary_id" as hofy_subsidiary_id,
        "hofy_subsidiary_name" as hofy_subsidiary_name,
        "id" as id,
        "is_dropship" as is_dropship,
        "is_main_hofy_warehouse" as is_main_hofy_warehouse,
        "is_warehouse_in_core_country" as is_warehouse_in_core_country,
        "ordered_on"::date as ordered_on,
        "parent_product_category" as parent_product_category,
        "price_amount" as price_amount,
        "price_amount_usd" as price_amount_usd,
        "product_brand" as product_brand,
        "product_category" as product_category,
        "product_name" as product_name,
        "purchase_order_currency" as purchase_order_currency,
        "purchase_order_id" as purchase_order_id,
        "purchase_order_reference" as purchase_order_reference,
        "quantity" as quantity,
        "received_quantity" as received_quantity,
        "sku" as sku,
        "status" as status,
        "supplier_billing_country_code" as supplier_billing_country_code,
        "supplier_billing_country_name" as supplier_billing_country_name,
        "supplier_id" as supplier_id,
        "supplier_name" as supplier_name,
        "supplier_name_top_20" as supplier_name_top_20,
        "unit_price_amount" as unit_price_amount,
        "unit_price_usd" as unit_price_amount_usd,
        "variant_id" as variant_id,
        "variant_style" as variant_style,
        "warehouse_country_code" as warehouse_country_code,
        "warehouse_country_name" as warehouse_country_name,
        "warehouse_country_region" as warehouse_country_region,
        "warehouse_id" as warehouse_id,
        "warehouse_name" as warehouse_name,
        "warranty" as warranty,
        "receipt_status" as receipt_status

    from source

)

select * from final
