-- stg_hofy_s3__collections.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_collections') }}

),

final as (

    select
        "assignment_exception" as assignment_exception,
        "assignment_id" as assignment_id,
        "assignment_public_id" as assignment_public_id,
        "assignment_status" as assignment_status,
        "collection_reason" as collection_reason,
        "contract_id" as contract_id,
        "courier" as courier,
        "courier_reference" as courier_reference,
        "current_warehouse_bin_identifier" as current_warehouse_bin_identifier,
        "from_country" as from_country,
        "from_country_is_core" as from_country_is_core,
        "from_country_name" as from_country_name,
        "from_country_region" as from_country_region,
        "hofy_warehouse_id" as hofy_warehouse_id,
        "hofy_warehouse_type" as hofy_warehouse_type,
        "inspection_completed_at" as inspection_completed_at,
        "inspection_grade" as inspection_grade,
        "inspection_in_progress_at" as inspection_in_progress_at,
        "inspection_pending_at" as inspection_pending_at,
        "inspection_status" as inspection_status,
        "is_loaner" as is_loaner,
        "is_main_hofy_warehouse" as is_main_hofy_warehouse,
        "is_redistribution" as is_redistribution,
        "is_replacement" as is_replacement,
        "is_store_and_reuse_collection" as is_store_and_reuse_collection,
        "is_user_offboarded" as is_user_offboarded,
        "item_id" as item_id,
        "item_location" as item_location,
        "item_ownership" as item_ownership,
        "item_serial_number" as item_serial_number,
        "item_status" as item_status,
        "latest_item_grade_on_inspection" as latest_item_grade_on_inspection,
        "manufacturer_part_code" as manufacturer_part_code,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "partner_organization_id" as partner_organization_id,
        "partner_organization_name" as partner_organization_name,
        "product_category" as product_category,
        "product_name" as product_name,
        "rental_contract_id" as rental_contract_id,
        "rental_contract_status" as rental_contract_status,
        "rental_contract_type" as rental_contract_type,
        "shipment_booked_on" as shipment_booked_on,
        "shipment_class" as shipment_class,
        "shipment_completed_on" as shipment_completed_on,
        "shipment_created_on" as shipment_created_on,
        "shipment_id" as shipment_id,
        "shipment_public_id" as shipment_public_id,
        "shipment_status" as shipment_status,
        "shipment_type" as shipment_type,
        "shipment_updated_date" as shipment_updated_date,
        "shipment_with_courier_on" as shipment_with_courier_on,
        "sku" as sku,
        "user_offboarded_at" as user_offboarded_at,
        "warehouse_id" as warehouse_id,
        "warehouse_name" as warehouse_name

    from source

)

select * from final
