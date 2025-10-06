-- stg_hofy_s3__assignments.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_assignments') }}

),

final as (

    select
        "assigned_user_country_code" as assigned_user_country_code,
        "assigned_user_country_is_core" as assigned_user_country_is_core,
        "assigned_user_country_name" as assigned_user_country_name,
        "assigned_user_region" as assigned_user_region,
        "assignment_exception" as assignment_exception,
        "assignment_notes" as assignment_notes,
        "collection_shipment_booked_on" as collection_shipment_booked_on,
        "collection_shipment_completed_on" as collection_shipment_completed_on,
        "collection_shipment_created_at" as collection_shipment_created_at,
        "collection_shipment_public_id" as collection_shipment_public_id,
        "collection_shipment_scheduled_on" as collection_shipment_scheduled_on,
        "collection_shipment_status" as collection_shipment_status,
        "collection_shipment_type" as collection_shipment_type,
        "collection_shipment_warehouse_country_in_core_country" as collection_shipment_warehouse_country_in_core_country,
        "collection_shipment_warehouse_country_name" as collection_shipment_warehouse_country_name,
        "collection_shipment_warehouse_country_region" as collection_shipment_warehouse_country_region,
        "collection_shipment_warehouse_name" as collection_shipment_warehouse_name,
        "collection_shipment_with_courier_on" as collection_shipment_with_courier_on,
        "configuration_status" as configuration_status,
        "configured_at" as configured_at,
        "contract_id" as contract_id,
        "created_at"::timestamp as created_at,
        "delivered_on" as delivered_on,
        "delivery_address_id" as delivery_address_id,
        "delivery_pending_at" as delivery_pending_at,
        "delivery_shipment_booked_on" as delivery_shipment_booked_on,
        "delivery_shipment_completed_on" as delivery_shipment_completed_on,
        "delivery_shipment_created_at" as delivery_shipment_created_at,
        "delivery_shipment_id" as delivery_shipment_id,
        "delivery_shipment_public_id" as delivery_shipment_public_id,
        "delivery_shipment_scheduled_on" as delivery_shipment_scheduled_on,
        "delivery_shipment_status" as delivery_shipment_status,
        "delivery_shipment_to_country_is_core" as delivery_shipment_to_country_is_core,
        "delivery_shipment_type" as delivery_shipment_type,
        "delivery_shipment_warehouse_country_in_core_country" as delivery_shipment_warehouse_country_in_core_country,
        "delivery_shipment_warehouse_country_name" as delivery_shipment_warehouse_country_name,
        "delivery_shipment_warehouse_country_region" as delivery_shipment_warehouse_country_region,
        "delivery_shipment_warehouse_name" as delivery_shipment_warehouse_name,
        "delivery_shipment_with_courier_on" as delivery_shipment_with_courier_on,
        "employee_start_date" as employee_start_date,
        "express_delivery_requested" as express_delivery_requested,
        "id" as id,
        "is_loaner" as is_loaner,
        "is_redistribution" as is_redistribution,
        "is_refurbished" as is_refurbished,
        "is_replacement" as is_replacement,
        "is_store_and_reuse" as is_store_and_reuse,
        "is_store_and_reuse_collection" as is_store_and_reuse_collection,
        "is_store_and_reuse_delivery" as is_store_and_reuse_delivery,
        "is_substitution" as is_substitution,
        "item_assignment_sequence" as item_assignment_sequence,
        "item_id" as item_id,
        "item_ownership" as item_ownership,
        "latest_delivery_on" as latest_delivery_on,
        "manufacturer_part_code" as manufacturer_part_code,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "original_rental_contract_id" as original_rental_contract_id,
        "parent_product_category" as parent_product_category,
        "product_brand" as product_brand,
        "product_category" as product_category,
        "product_name" as product_name,
        "public_id" as public_id,
        "public_item_id" as public_item_id,
        "rental_contract_id" as rental_contract_id,
        "serial_number" as serial_number,
        "sku" as sku,
        "status" as status,
        "status_updated_at" as status_updated_at,
        "supplier_name" as supplier_name,
        "update_otd_reason" as update_otd_reason,
        "user_id" as user_id,
        "user_name" as user_name,
        "variant_id" as variant_id,
        "was_new_starter_delivery" as was_new_starter_delivery,
        "is_on_hold" as is_on_hold,
        "collection_reason" as collection_reason
    from source

)

select * from final
