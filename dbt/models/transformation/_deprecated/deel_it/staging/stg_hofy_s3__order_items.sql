-- stg_hofy_s3__order_items.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_order_items') }}

),

final as (

    select
        "assignment_id" as assignment_id,
        "budget_amount" as budget_amount,
        "budget_amount_gbp" as budget_amount_gbp,
        "budget_currency" as budget_currency,
        "contract_id" as contract_id,
        "created_at" as created_at,
        "custom_sourcing_fee_gbp" as custom_sourcing_fee_gbp,
        "decision_at" as decision_at,
        "delivered_on" as delivered_on,
        "delivery_address_id" as delivery_address_id,
        "express_delivery_requested" as express_delivery_requested,
        "id" as id,
        "is_approved" as is_approved,
        "is_main_hofy_warehouse" as is_main_hofy_warehouse,
        "is_warehouse_in_core_country" as is_warehouse_in_core_country,
        "item_id" as item_id,
        "order_id" as order_id,
        "order_item_status" as order_item_status,
        "order_status" as order_status,
        "organization_approved_order_sequence" as organization_approved_order_sequence,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "organization_user_first_order_sequence" as organization_user_first_order_sequence,
        "parent_product_category" as parent_product_category,
        "payment_schema" as payment_schema,
        "product_brand" as product_brand,
        "product_category" as product_category,
        "product_name" as product_name,
        "service_bundle_id" as service_bundle_id,
        "sku" as sku,
        "tcv_gbp" as tcv_gbp,
        "to_country_code" as to_country_code,
        "to_country_is_core" as to_country_is_core,
        "to_country_name" as to_country_name,
        "to_country_region" as to_country_region,
        "user_approved_order_sequence" as user_approved_order_sequence,
        "user_id" as user_id,
        "variant_id" as variant_id,
        "warehouse_country_name" as warehouse_country_name,
        "warehouse_country_region" as warehouse_country_region,
        "warehouse_id" as warehouse_id,
        "warehouse_name" as warehouse_name,
        "warranty_bundle_id" as warranty_bundle_id,
        "was_custom_sourced" as was_custom_sourced,
        "with_courier_on" as with_courier_on

    from source

)

select * from final
