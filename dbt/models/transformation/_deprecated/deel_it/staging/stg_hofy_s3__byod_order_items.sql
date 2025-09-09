-- stg_hofy_s3__byod_order_items.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}


with final as (

    select
        -- IDs
        "byod_order_item_id" as byod_order_item_id,
        "byod_order_id" as byod_order_id,
        "byod_order_public_id" as byod_order_public_id,
        "order_reference" as order_reference,
        "courier_reference" as courier_reference,
        "variant_id" as variant_id,
        "sku" as sku,
        "os" as os,
        "warehouse_id" as warehouse_id,
        "organization_id" as organization_id,
        "deel_uuid" as deel_uuid,

        -- Strings
        "storage_fee_currency" as storage_fee_currency,
        "unit_purchase_price_currency" as unit_purchase_price_currency,
        "status" as status,
        "tracking_link" as tracking_link,
        "variant_style" as variant_style,
        "product_name" as product_name,
        "product_brand" as product_brand,
        "product_category" as product_category,
        "warehouse_name" as warehouse_name,
        "warehouse_country_code" as warehouse_country_code,
        "warehouse_country_name" as warehouse_country_name,
        "warehouse_country_region" as warehouse_country_region,
        "organization_name" as organization_name,
        "organization_type" as organization_type,
        "organization_status" as organization_status,

        -- Numerics
        "storage_fee_amount" as storage_fee_amount,
        "unit_purchase_price_amount" as unit_purchase_price_amount,
        "grace_period_in_months" as grace_period_in_months,
        "expected_quantity" as expected_quantity,
        "received_quantity" as received_quantity,
        "outstanding_quantity" as outstanding_quantity,

        -- Booleans
        "is_warehouse_in_core_country" as is_warehouse_in_core_country,
        "is_main_hofy_warehouse" as is_main_hofy_warehouse,
        "deel_it_ready" as is_deel_it_ready,

        -- Timestamps
        "created_at"::timestamp as created_at,
        "completed_at"::timestamp as completed_at,
        "updated_at"::timestamp as updated_at,
        "estimated_receive_on"::timestamp as estimated_receive_on,
        "partially_received_at"::timestamp as partially_received_at,
        "with_courier_at"::timestamp as with_courier_at,
        "deel_last_updated_at"::timestamp as deel_last_updated_at

    from {{ source('hofy_s3', 'fct_byod_order_items') }}

)

select * from final
