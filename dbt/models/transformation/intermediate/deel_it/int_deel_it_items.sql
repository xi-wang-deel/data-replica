-- int_deel_it_items

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_items as (

    select
        id,
        serial_number,
        variant_id,
        received_on,
        status,
        grade,
        location,
        assigned_warehouse_id,
        assigned_hofy_warehouse_bin_id,
        ownership,
        hofy_subsidiary_id,
        purchase_order_item_id,
        created_at,
        purchased_at,
        updated_at,
        usable_in_store_and_reuse,
        assigned_user_id,
        valuation_initial_cost_amount,
        valuation_initial_cost_currency,
        valuation_current_value_amount,
        valuation_current_value_currency,
        clearance_quote_amount,
        clearance_quote_currency,
        clearance_value_amount,
        clearance_value_currency,
        public_id,
        valuation_initial_cost_source,
        is_device_locked,
        billing_entity_id
    from {{ ref('stg_deel_it_public__items') }}

),

purchase_order_items as (

    select
        id,
        purchase_order_id
    from {{ ref('stg_deel_it_public__purchase_order_items') }}

),

purchase_order as (

    select
        id,
        is_dropship
    from {{ ref('stg_deel_it_public__purchase_orders') }}

),

variants as (

    select
        id,
        sku,
        manufacturer_part_code,
        product_id,
        product_name,
        product_brand,
        product_brand_top_20,
        product_category,
        parent_product_category,
        case
            when internal_in_organization_id is not null
                then 'organization'
            else 'hofy'
        end as uploaded_by,
        variant_style,
        os
    from {{ ref('int_deel_it_variants') }}

),

item_barcodes as (

    select
        item_id,
        listagg(barcode, ',') within group (order by barcode) as barcodes
    from {{ ref('stg_deel_it_public__item_codes') }}
    group by item_id

),

warehouses as (

    select
        warehouse_id,
        warehouse_name,
        hofy_warehouse_id,
        hofy_warehouse_type,
        is_main_hofy_warehouse,
        warehouse_country_code,
        warehouse_country_name,
        is_warehouse_in_core_country
    from {{ ref('int_deel_it_warehouses') }}

),

hofy_warehouse_bins as (

    select
        id,
        hofy_warehouse_id,
        identifier
    from {{ ref('stg_deel_it_public__hofy_warehouse_bins') }}

),

item_gradings as (

    select
        item_id,
        latest_inspection_status,
        latest_inspection_pending_at,
        latest_inspection_in_progress_at,
        latest_inspection_completed_at,
        latest_inspection_item_grade,
        latest_inspection_damage_note,
        latest_inspection_damaged_parts,
        latest_inspection_damaged_parts_note,
        latest_inspection_missing_parts,
        latest_inspection_missing_parts_note,
        latest_inspection_is_missing_original_packaging,
        latest_inspection_device_check_status,
        latest_inspection_device_check_status_updated_at,
        latest_inspection_activation_lock_removal_status,
        latest_inspection_activation_lock_removal_status_updated_at,
        latest_inspection_org_mdm_removal_status,
        latest_inspection_org_mdm_removal_status_updated_at,
        latest_inspection_user_account_removal_status,
        latest_inspection_user_account_removal_status_updated_at
    from {{ ref('int_deel_it_item_latest_grading') }}

),

hofy_subsidiaries as (

    select
        id,
        hofy_subsidiary_name,
        located_in
    from {{ ref('stg_deel_it_public__hofy_subsidiaries') }}

),

initial_warehouse as (

    select
        item_id,
        initial_warehouse_id,
        initial_warehouse_name
    from {{ ref('int_deel_it_item_initial_warehouse') }}

),

latest_item_delivery as (

    select
        item_id,
        to_country as to_country_code,
        to_country_name,
        to_country_state,
        to_country_region,
        to_country_is_core,
        delivered_on
    from {{ ref('int_deel_it_deliveries') }}
    where item_delivery_reverse_sequence = 1

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

asset_tracker_details as (

    select
        item_id,
        organization_id as asset_tracker_organization_id,
        created_at as asset_tracker_uploaded_at,
        purchased_at as asset_tracker_purchased_at,
        end_of_life_on as asset_tracker_end_of_life_on,
        purchase_value_amount as asset_tracker_purchase_value_amount,
        purchase_value_currency as asset_tracker_purchase_value_currency
    from {{ ref('stg_deel_it_public__organization_asset_details') }}
    qualify row_number() over (partition by item_id order by created_at desc) = 1

),

organizations as (

    select
        id,
        name
    from {{ ref('stg_deel_it_public__organizations') }}

),

billing_entities as (

    select
        id,
        billing_entity_name
    from {{ ref('int_deel_it_billing_entities') }}

),

item_details as (
    select
        items.id as item_id,
        -- Logic to get the latest BYOD order item ID for an item.
        -- If an item is BYOD, it will always remain BYOD throughout its lifecycle.
        -- This ensures we capture the most recent BYOD relationship for each item.
        max(byod_order_items.byod_order_item_id) as byod_order_item_id
    from raw_items as items
        left join {{ ref('stg_deel_it_public__contracts') }} as contracts
            on items.id = contracts.main_item_id
        left join {{ ref('stg_deel_it_public__management_contracts') }} as management_contracts
            on contracts.id = management_contracts.contract_id
        left join {{ ref('stg_deel_it_public__store_and_reuse_contract_details') }} as store_reuse
            on management_contracts.id = store_reuse.management_contract_id
        left join {{ ref('stg_deel_it_public__byod_item_storage_details') }} as byod_storage_details
            on store_reuse.id = byod_storage_details.store_and_reuse_contract_detail_id
        left join {{ ref('stg_deel_it_public__byod_order_items') }} as byod_order_items
            on byod_storage_details.byod_order_item_id = byod_order_items.byod_order_item_id
    where byod_order_items.byod_order_item_id is not null
    group by items.id
),

final as (

    select
        raw_items.id,
        raw_items.public_id,
        raw_items.serial_number,
        raw_items.variant_id,
        raw_items.received_on,
        raw_items.status,
        raw_items.grade,
        raw_items.location as item_location,
        coalesce(raw_items.location = 'with_user', false) as is_item_currently_with_user,
        raw_items.assigned_warehouse_id,
        raw_items.assigned_hofy_warehouse_bin_id,
        raw_items.ownership,
        raw_items.hofy_subsidiary_id,
        raw_items.purchase_order_item_id,
        raw_items.created_at,
        raw_items.purchased_at,
        raw_items.updated_at,
        raw_items.usable_in_store_and_reuse,
        raw_items.assigned_user_id,
        raw_items.valuation_initial_cost_amount,
        raw_items.valuation_initial_cost_currency,
        round(
            raw_items.valuation_initial_cost_amount
            * fx_gbp_initial.rate,
            2
        ) as valuation_initial_cost_amount_gbp,
        round(
            raw_items.valuation_initial_cost_amount
            * fx_usd_initial.rate,
            2
        ) as valuation_initial_cost_amount_usd,
        raw_items.valuation_current_value_amount,
        raw_items.valuation_current_value_currency,
        round(
            raw_items.valuation_current_value_amount
            * fx_gbp_current.rate,
            2
        ) as valuation_current_value_amount_gbp,
        round(
            raw_items.valuation_current_value_amount
            * fx_usd_current.rate,
            2
        ) as valuation_current_value_amount_usd,
        raw_items.clearance_quote_amount,
        raw_items.clearance_quote_currency,
        raw_items.clearance_value_amount,
        raw_items.clearance_value_currency,
        raw_items.is_device_locked,
        raw_items.billing_entity_id,
        billing_entities.billing_entity_name,
        variants.sku,
        variants.manufacturer_part_code,
        variants.product_id,
        variants.product_name,
        variants.product_brand,
        variants.product_brand_top_20,
        variants.product_category,
        variants.parent_product_category,
        variants.uploaded_by,
        variants.variant_style,
        variants.os,
        item_barcodes.barcodes,
        warehouses.warehouse_name as assigned_warehouse_name,
        warehouses.warehouse_country_code as assigned_warehouse_country_code,
        warehouses.warehouse_country_name as assigned_warehouse_country_name,
        warehouses.is_warehouse_in_core_country as assigned_warehouse_is_in_core_country,
        warehouses.hofy_warehouse_id,
        warehouses.hofy_warehouse_type as assigned_warehouse_type,
        warehouses.is_main_hofy_warehouse,
        coalesce(warehouses.warehouse_id is not null, false) as is_at_warehouse,
        coalesce(warehouses.hofy_warehouse_id is not null, false) as is_at_hofy_warehouse,
        coalesce(warehouses.is_main_hofy_warehouse, false) as is_at_main_hofy_warehouse,
        hofy_warehouse_bins.identifier as assigned_hofy_warehouse_bin_identifier,
        item_gradings.latest_inspection_item_grade,
        item_gradings.latest_inspection_status,
        item_gradings.latest_inspection_pending_at,
        item_gradings.latest_inspection_in_progress_at,
        item_gradings.latest_inspection_completed_at,
        item_gradings.latest_inspection_damage_note,
        item_gradings.latest_inspection_damaged_parts,
        item_gradings.latest_inspection_damaged_parts_note,
        item_gradings.latest_inspection_missing_parts,
        item_gradings.latest_inspection_missing_parts_note,
        item_gradings.latest_inspection_is_missing_original_packaging,
        item_gradings.latest_inspection_device_check_status,
        item_gradings.latest_inspection_device_check_status_updated_at,
        item_gradings.latest_inspection_activation_lock_removal_status,
        item_gradings.latest_inspection_activation_lock_removal_status_updated_at,
        item_gradings.latest_inspection_org_mdm_removal_status,
        item_gradings.latest_inspection_org_mdm_removal_status_updated_at,
        item_gradings.latest_inspection_user_account_removal_status,
        item_gradings.latest_inspection_user_account_removal_status_updated_at,
        hofy_subsidiaries.hofy_subsidiary_name,
        hofy_subsidiaries.located_in as hofy_subsidiary_located_in,
        latest_item_delivery.to_country_code as last_delivered_to_country_code,
        latest_item_delivery.to_country_state as last_delivered_to_country_state,
        latest_item_delivery.to_country_name as last_delivered_to_country_name,
        latest_item_delivery.to_country_region as last_delivered_to_country_region,
        latest_item_delivery.to_country_is_core as last_delivered_to_country_is_core,
        latest_item_delivery.delivered_on as last_delivered_on,
        initial_warehouse.initial_warehouse_id,
        initial_warehouse.initial_warehouse_name,
        purchase_order.is_dropship,
        raw_items.valuation_initial_cost_source,
        asset_tracker_details.asset_tracker_organization_id,
        organizations.name as asset_tracker_organization_name,
        asset_tracker_details.asset_tracker_uploaded_at,
        asset_tracker_details.asset_tracker_purchased_at,
        asset_tracker_details.asset_tracker_end_of_life_on,
        asset_tracker_details.asset_tracker_purchase_value_amount,
        asset_tracker_details.asset_tracker_purchase_value_currency,
        coalesce(item_details.byod_order_item_id is not null, false) as is_byod_item
    from raw_items
        left join variants
            on raw_items.variant_id = variants.id
        left join item_barcodes
            on raw_items.id = item_barcodes.item_id
        left join warehouses
            on raw_items.assigned_warehouse_id = warehouses.warehouse_id
        left join hofy_warehouse_bins
            on raw_items.assigned_hofy_warehouse_bin_id = hofy_warehouse_bins.id
        left join item_gradings
            on raw_items.id = item_gradings.item_id
        left join hofy_subsidiaries
            on raw_items.hofy_subsidiary_id = hofy_subsidiaries.id
        left join latest_item_delivery
            on raw_items.id = latest_item_delivery.item_id
        left join initial_warehouse
            on raw_items.id = initial_warehouse.item_id
        left join purchase_order_items
            on raw_items.purchase_order_item_id = purchase_order_items.id
        left join purchase_order
            on purchase_order_items.purchase_order_id = purchase_order.id
        left join fx_rates as fx_gbp_initial
            on
                raw_items.received_on = fx_gbp_initial.apply_on
                and raw_items.valuation_initial_cost_currency = fx_gbp_initial.from_currency
                and fx_gbp_initial.to_currency = 'GBP'
        left join fx_rates as fx_usd_initial
            on
                raw_items.received_on = fx_usd_initial.apply_on
                and raw_items.valuation_initial_cost_currency = fx_usd_initial.from_currency
                and fx_usd_initial.to_currency = 'USD'
        left join fx_rates as fx_gbp_current
            on
                fx_gbp_current.apply_on = current_date()
                and raw_items.valuation_current_value_currency = fx_gbp_current.from_currency
                and fx_gbp_current.to_currency = 'GBP'
        left join fx_rates as fx_usd_current
            on
                fx_usd_current.apply_on = current_date()
                and raw_items.valuation_current_value_currency = fx_usd_current.from_currency
                and fx_usd_current.to_currency = 'USD'
        left join asset_tracker_details
            on raw_items.id = asset_tracker_details.item_id
        left join organizations
            on asset_tracker_details.asset_tracker_organization_id = organizations.id
        left join billing_entities
            on raw_items.billing_entity_id = billing_entities.id
        left join item_details
            on raw_items.id = item_details.item_id

)

select * from final
