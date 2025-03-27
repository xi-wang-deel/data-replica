-- fact_deel_it_items.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        assigned_organization_id,
        assigned_user_id,
        assigned_warehouse_id,
        hofy_subsidiary_id,
        id,
        initial_warehouse_id,
        latest_active_contract_id,
        latest_contract_id,
        procured_by_hofy_subsidiary_id,
        procured_to_warehouse_id,
        public_id,
        purchase_order_item_id,
        supplier_id,
        variant_id,

        -- strings
        assigned_hofy_warehouse_bin_identifier,
        assigned_organization_name,
        assigned_user_country_code,
        assigned_user_country_name,
        assigned_user_region,
        assigned_warehouse_country_code,
        assigned_warehouse_country_name,
        assigned_warehouse_name,
        assigned_warehouse_type,
        barcodes,
        clearance_quote_currency,
        clearance_value_currency,
        current_item_grade,
        hofy_subsidiary_located_in,
        hofy_subsidiary_name,
        initial_warehouse_name,
        item_location,
        last_delivered_to_country_code,
        last_delivered_to_country_state,
        latest_active_contract_type,
        latest_contract_type,
        latest_inspection_activation_lock_removal_status,
        latest_inspection_damage_note,
        latest_inspection_damanged_parts,
        latest_inspection_damanged_parts_note,
        latest_inspection_device_check_status,
        latest_inspection_item_grade,
        latest_inspection_missing_parts,
        latest_inspection_missing_parts_note,
        latest_inspection_org_mdm_removal_status,
        latest_inspection_user_account_removal_status,
        manufacturer_part_code,
        origin,
        ownership,
        parent_product_category,
        procured_by_hofy_subsidiary_name,
        procured_to_warehouse_name,
        product_brand,
        product_brand_top_20,
        product_category,
        product_name,
        serial_number,
        sku,
        status,
        supplier_name,
        supplier_name_top_20,
        uploaded_by,
        valuation_current_value_currency,
        valuation_initial_cost_currency,
        valuation_initial_cost_source,
        dlm_enrollment_subcontract_type,

        -- numerics
        clearance_quote_amount,
        clearance_value_amount,
        valuation_current_value_amount,
        valuation_current_value_amount_gbp,
        valuation_initial_cost_amount,
        valuation_initial_cost_amount_gbp,
        dlm_enrollment_initial_duration,
        dlm_remaining_months,
        device_age_months,

        -- booleans
        assigned_user_country_is_core,
        assigned_warehouse_is_in_core_country,
        is_at_hofy_warehouse,
        is_at_main_hofy_warehouse,
        is_at_warehouse,
        is_dropship,
        is_latest_rental_contract_ended,
        is_on_active_contract,
        is_device_locked,
        latest_inspection_is_missing_original_packaging,
        usable_in_store_and_reuse,
        is_dlm_enrolled,

        -- dates
        created_at,
        last_delivered_on,
        latest_inspection_activation_lock_removal_status_updated_at,
        latest_inspection_device_check_status_updated_at,
        latest_inspection_org_mdm_removal_status_updated_at,
        latest_inspection_user_account_removal_status_updated_at,
        purchased_at,
        received_on,
        updated_at,
        dlm_enrollment_date

    from {{ ref('stg_hofy_s3__items') }}

)

select * from final
