-- stg_hofy_s3__items.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy']
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'dim_items') }}

),

final as (

    select
        "assigned_hofy_warehouse_bin_identifier" as assigned_hofy_warehouse_bin_identifier,
        "assigned_organization_id" as assigned_organization_id,
        "assigned_organization_name" as assigned_organization_name,
        "assigned_user_country_code" as assigned_user_country_code,
        "assigned_user_country_is_core" as assigned_user_country_is_core,
        "assigned_user_country_name" as assigned_user_country_name,
        "assigned_user_id" as assigned_user_id,
        "assigned_user_region" as assigned_user_region,
        "assigned_warehouse_country_code" as assigned_warehouse_country_code,
        "assigned_warehouse_country_name" as assigned_warehouse_country_name,
        "assigned_warehouse_id" as assigned_warehouse_id,
        "assigned_warehouse_is_in_core_country" as assigned_warehouse_is_in_core_country,
        "assigned_warehouse_name" as assigned_warehouse_name,
        "assigned_warehouse_type" as assigned_warehouse_type,
        "barcodes" as barcodes,
        "clearance_quote_amount" as clearance_quote_amount,
        "clearance_quote_currency" as clearance_quote_currency,
        "clearance_value_amount" as clearance_value_amount,
        "clearance_value_currency" as clearance_value_currency,
        "created_at" as created_at,
        "current_item_grade" as current_item_grade,
        "hofy_subsidiary_id" as hofy_subsidiary_id,
        "hofy_subsidiary_located_in" as hofy_subsidiary_located_in,
        "hofy_subsidiary_name" as hofy_subsidiary_name,
        "id" as id,
        "initial_warehouse_id" as initial_warehouse_id,
        "initial_warehouse_name" as initial_warehouse_name,
        "is_at_hofy_warehouse" as is_at_hofy_warehouse,
        "is_at_main_hofy_warehouse" as is_at_main_hofy_warehouse,
        "is_at_warehouse" as is_at_warehouse,
        "is_dropship" as is_dropship,
        "is_latest_rental_contract_ended" as is_latest_rental_contract_ended,
        "is_on_active_contract" as is_on_active_contract,
        "item_location" as item_location,
        "last_delivered_on" as last_delivered_on,
        "last_delivered_to_country_code" as last_delivered_to_country_code,
        "last_delivered_to_country_state" as last_delivered_to_country_state,
        "latest_active_contract_id" as latest_active_contract_id,
        "latest_active_contract_type" as latest_active_contract_type,
        "latest_contract_id" as latest_contract_id,
        "latest_contract_type" as latest_contract_type,
        "latest_inspection_activation_lock_removal_status" as latest_inspection_activation_lock_removal_status,
        "latest_inspection_activation_lock_removal_status_updated_at" as latest_inspection_activation_lock_removal_status_updated_at,
        "latest_inspection_damage_note" as latest_inspection_damage_note,
        "latest_inspection_damanged_parts" as latest_inspection_damanged_parts,
        "latest_inspection_damanged_parts_note" as latest_inspection_damanged_parts_note,
        "latest_inspection_device_check_status" as latest_inspection_device_check_status,
        "latest_inspection_device_check_status_updated_at" as latest_inspection_device_check_status_updated_at,
        "latest_inspection_is_missing_original_packaging" as latest_inspection_is_missing_original_packaging,
        "latest_inspection_item_grade" as latest_inspection_item_grade,
        "latest_inspection_missing_parts" as latest_inspection_missing_parts,
        "latest_inspection_missing_parts_note" as latest_inspection_missing_parts_note,
        "latest_inspection_org_mdm_removal_status" as latest_inspection_org_mdm_removal_status,
        "latest_inspection_org_mdm_removal_status_updated_at" as latest_inspection_org_mdm_removal_status_updated_at,
        "latest_inspection_user_account_removal_status" as latest_inspection_user_account_removal_status,
        "latest_inspection_user_account_removal_status_updated_at" as latest_inspection_user_account_removal_status_updated_at,
        "manufacturer_part_code" as manufacturer_part_code,
        "origin" as origin,
        "ownership" as ownership,
        "parent_product_category" as parent_product_category,
        "procured_by_hofy_subsidiary_id" as procured_by_hofy_subsidiary_id,
        "procured_by_hofy_subsidiary_name" as procured_by_hofy_subsidiary_name,
        "procured_to_warehouse_id" as procured_to_warehouse_id,
        "procured_to_warehouse_name" as procured_to_warehouse_name,
        "product_brand" as product_brand,
        "product_brand_top_20" as product_brand_top_20,
        "product_category" as product_category,
        "product_name" as product_name,
        "public_id" as public_id,
        "purchase_order_item_id" as purchase_order_item_id,
        "purchased_at" as purchased_at,
        "received_on" as received_on,
        "serial_number" as serial_number,
        "sku" as sku,
        "status" as status,
        "supplier_id" as supplier_id,
        "supplier_name" as supplier_name,
        "supplier_name_top_20" as supplier_name_top_20,
        "updated_at" as updated_at,
        "uploaded_by" as uploaded_by,
        "usable_in_store_and_reuse" as usable_in_store_and_reuse,
        "valuation_current_value_amount" as valuation_current_value_amount,
        "valuation_current_value_amount_gbp" as valuation_current_value_amount_gbp,
        "valuation_current_value_currency" as valuation_current_value_currency,
        "valuation_initial_cost_amount" as valuation_initial_cost_amount,
        "valuation_initial_cost_amount_gbp" as valuation_initial_cost_amount_gbp,
        "valuation_initial_cost_currency" as valuation_initial_cost_currency,
        "valuation_initial_cost_source" as valuation_initial_cost_source,
        "variant_id" as variant_id,
        "variant_style" as variant_style,
        "os" as os,
        "is_device_locked" as is_device_locked,
        "is_dlm_enrolled" as is_dlm_enrolled,
        "dlm_enrollment_subcontract_type" as dlm_enrollment_subcontract_type,
        "dlm_enrollment_date" as dlm_enrollment_date,
        "dlm_enrollment_initial_duration" as dlm_enrollment_initial_duration,
        "dlm_remaining_months" as dlm_remaining_months,
        "asset_tracker_organization_id" as asset_tracker_organization_id,
        "asset_tracker_organization_name" as asset_tracker_organization_name,
        "asset_tracker_uploaded_at" as asset_tracker_uploaded_at,
        "asset_tracker_purchased_at" as asset_tracker_purchased_at,
        "asset_tracker_end_of_life_on" as asset_tracker_end_of_life_on,
        "asset_tracker_purchase_value_amount" as asset_tracker_purchase_value_amount,
        "asset_tracker_purchase_value_currency" as asset_tracker_purchase_value_currency,


        -- pipeline_error fix
        null as device_age_months
    --         "device_age_months" as device_age_months
    from source

)

select * from final
