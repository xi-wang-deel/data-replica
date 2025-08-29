-- fact_deel_it_items.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with raw_items as (

    select *
    from {{ ref('int_deel_it_items') }}

),

purchase_order_items as (

    select
        id as purchase_order_item_id,
        supplier_id,
        supplier_name,
        supplier_name_top_20,
        warehouse_id,
        warehouse_name,
        hofy_subsidiary_id,
        hofy_subsidiary_name
    from {{ ref('int_deel_it_purchase_order_items') }}

),

latest_rental_contracts as (

    select
        item_id,
        is_latest_rental_contract_ended
    from {{ ref('int_deel_it_item_latest_rental_contract') }}

),

users as (

    select
        user_id,
        organization_id as assigned_organization_id,
        organization_name as assigned_organization_name,
        country_code as assigned_user_country_code,
        country_name as assigned_user_country_name,
        region as assigned_user_region,
        is_core as assigned_user_country_is_core
    from {{ ref('int_deel_it_users') }}

),

latest_contracts as (

    select
        item_id,
        is_on_active_contract,
        latest_active_contract_id,
        latest_active_contract_type,
        latest_contract_id,
        latest_contract_type
    from {{ ref('int_deel_it_item_active_contracts') }}

),

latest_item_delivery as (

    select
        item_id,
        to_country as to_country_code,
        to_country_state,
        delivered_on
    from {{ ref('int_deel_it_deliveries') }}
    where item_delivery_reverse_sequence = 1

),

dlm_status as (

    select
        item_id,
        is_dlm_enrolled,
        dlm_enrollment_subcontract_type,
        dlm_enrollment_date,
        dlm_enrollment_initial_duration,
        dlm_remaining_months
    from {{ ref('int_deel_it_item_dlm_status') }}

),

items as (

    select
        raw_items.id,
        raw_items.public_id,
        raw_items.serial_number,
        raw_items.barcodes,
        raw_items.variant_id,
        raw_items.variant_style,
        raw_items.os,
        raw_items.sku,
        raw_items.manufacturer_part_code,
        datediff(
            'month',
            coalesce(cast(raw_items.purchased_at as date), cast(raw_items.asset_tracker_purchased_at as date)),
            current_date()
        ) as device_age_months,
        raw_items.product_name,
        raw_items.product_brand,
        raw_items.product_brand_top_20,
        raw_items.product_category,
        raw_items.parent_product_category,
        purchase_order_items.supplier_id,
        purchase_order_items.supplier_name,
        purchase_order_items.supplier_name_top_20,
        purchase_order_items.warehouse_id as procured_to_warehouse_id,
        purchase_order_items.warehouse_name as procured_to_warehouse_name,
        purchase_order_items.hofy_subsidiary_id as procured_by_hofy_subsidiary_id,
        purchase_order_items.hofy_subsidiary_name as procured_by_hofy_subsidiary_name,
        raw_items.valuation_initial_cost_amount,
        raw_items.valuation_initial_cost_currency,
        raw_items.valuation_initial_cost_amount_gbp,
        raw_items.valuation_initial_cost_amount_usd,
        raw_items.valuation_current_value_amount,
        raw_items.valuation_current_value_currency,
        raw_items.valuation_current_value_amount_gbp,
        raw_items.valuation_current_value_amount_usd,
        raw_items.clearance_quote_amount,
        raw_items.clearance_quote_currency,
        raw_items.clearance_value_amount,
        raw_items.clearance_value_currency,
        raw_items.received_on,
        raw_items.status,
        coalesce(raw_items.grade, raw_items.latest_inspection_item_grade) as current_item_grade,
        raw_items.latest_inspection_item_grade,
        raw_items.latest_inspection_damage_note,
        raw_items.latest_inspection_damaged_parts,
        raw_items.latest_inspection_damaged_parts_note,
        raw_items.latest_inspection_missing_parts,
        raw_items.latest_inspection_missing_parts_note,
        raw_items.latest_inspection_is_missing_original_packaging,
        raw_items.latest_inspection_device_check_status,
        raw_items.latest_inspection_device_check_status_updated_at,
        raw_items.latest_inspection_activation_lock_removal_status,
        raw_items.latest_inspection_activation_lock_removal_status_updated_at,
        raw_items.latest_inspection_org_mdm_removal_status,
        raw_items.latest_inspection_org_mdm_removal_status_updated_at,
        raw_items.latest_inspection_user_account_removal_status,
        raw_items.latest_inspection_user_account_removal_status_updated_at,
        raw_items.usable_in_store_and_reuse,
        raw_items.ownership,
        raw_items.hofy_subsidiary_id,
        raw_items.hofy_subsidiary_name,
        raw_items.hofy_subsidiary_located_in,
        latest_item_delivery.to_country_code as last_delivered_to_country_code,
        latest_item_delivery.to_country_state as last_delivered_to_country_state,
        latest_item_delivery.delivered_on as last_delivered_on,
        raw_items.purchase_order_item_id,
        raw_items.created_at,
        raw_items.purchased_at,
        raw_items.updated_at,
        coalesce(latest_rental_contracts.is_latest_rental_contract_ended, false) as is_latest_rental_contract_ended,
        raw_items.item_location,
        raw_items.assigned_user_id,
        raw_items.assigned_warehouse_id,
        raw_items.billing_entity_id,
        raw_items.billing_entity_name,
        raw_items.assigned_warehouse_name,
        raw_items.assigned_warehouse_country_code,
        raw_items.assigned_warehouse_country_name,
        raw_items.assigned_warehouse_is_in_core_country,
        raw_items.assigned_hofy_warehouse_bin_identifier,
        raw_items.assigned_warehouse_type,
        raw_items.is_at_warehouse,
        raw_items.is_at_hofy_warehouse,
        raw_items.is_at_main_hofy_warehouse,
        raw_items.initial_warehouse_id,
        raw_items.initial_warehouse_name,
        users.assigned_organization_id,
        users.assigned_organization_name,
        users.assigned_user_country_code,
        users.assigned_user_country_name,
        users.assigned_user_region,
        users.assigned_user_country_is_core,
        raw_items.is_dropship,
        raw_items.is_device_locked,
        latest_contracts.is_on_active_contract,
        latest_contracts.latest_contract_id,
        latest_contracts.latest_contract_type,
        latest_contracts.latest_active_contract_id,
        latest_contracts.latest_active_contract_type,
        raw_items.uploaded_by,
        case
            when raw_items.uploaded_by = 'organization' then 'uploaded'
            else latest_contracts.latest_contract_type
        end as origin,
        raw_items.valuation_initial_cost_source,
        raw_items.asset_tracker_organization_id,
        raw_items.asset_tracker_organization_name,
        raw_items.asset_tracker_uploaded_at,
        raw_items.asset_tracker_purchased_at,
        raw_items.asset_tracker_end_of_life_on,
        raw_items.asset_tracker_purchase_value_amount,
        raw_items.asset_tracker_purchase_value_currency,
        dlm_status.is_dlm_enrolled,
        dlm_status.dlm_enrollment_subcontract_type,
        dlm_status.dlm_enrollment_date,
        dlm_status.dlm_enrollment_initial_duration,
        dlm_status.dlm_remaining_months,
        raw_items.is_byod_item
    from raw_items
        left join purchase_order_items
            on
                raw_items.purchase_order_item_id
                = purchase_order_items.purchase_order_item_id
        left join latest_rental_contracts
            on raw_items.id = latest_rental_contracts.item_id
        left join users
            on raw_items.assigned_user_id = users.user_id
        left join latest_contracts
            on raw_items.id = latest_contracts.item_id
        left join latest_item_delivery
            on raw_items.id = latest_item_delivery.item_id
        left join dlm_status
            on raw_items.id = dlm_status.item_id

),

final as (

    select
        -- IDs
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
        asset_tracker_organization_id,
        billing_entity_id,

        -- Strings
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
        latest_inspection_damaged_parts as latest_inspection_damanged_parts,
        latest_inspection_damaged_parts_note as latest_inspection_damanged_parts_note,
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
        asset_tracker_organization_name,
        asset_tracker_purchase_value_currency,
        variant_style,
        os,
        billing_entity_name,

        -- Numerics
        clearance_quote_amount,
        clearance_value_amount,
        valuation_current_value_amount,
        valuation_current_value_amount_gbp,
        valuation_current_value_amount_usd,
        valuation_initial_cost_amount,
        valuation_initial_cost_amount_gbp,
        valuation_initial_cost_amount_usd,
        dlm_enrollment_initial_duration,
        dlm_remaining_months,
        device_age_months,
        asset_tracker_purchase_value_amount,

        -- Booleans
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
        is_byod_item,

        -- Dates
        created_at,
        last_delivered_on,
        latest_inspection_activation_lock_removal_status_updated_at,
        latest_inspection_device_check_status_updated_at,
        latest_inspection_org_mdm_removal_status_updated_at,
        latest_inspection_user_account_removal_status_updated_at,
        purchased_at,
        received_on,
        updated_at,
        dlm_enrollment_date,
        asset_tracker_uploaded_at,
        asset_tracker_purchased_at,
        asset_tracker_end_of_life_on

    from items

)

select * from final
