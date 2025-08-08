-- fact_deel_it_assignments.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        collection_shipment_public_id,
        contract_id,
        delivery_address_id,
        delivery_shipment_id,
        delivery_shipment_public_id,
        id,
        item_id,
        organization_id,
        original_rental_contract_id,
        public_id,
        public_item_id,
        rental_contract_id,
        user_id,
        variant_id,

        -- strings
        assigned_user_country_code,
        assigned_user_country_name,
        assigned_user_region,
        assignment_exception,
        assignment_notes,
        collection_shipment_status,
        collection_shipment_type,
        collection_shipment_warehouse_country_name,
        collection_shipment_warehouse_country_region,
        collection_shipment_warehouse_name,
        configuration_status,
        delivery_shipment_status,
        delivery_shipment_type,
        delivery_shipment_warehouse_country_name,
        delivery_shipment_warehouse_country_region,
        delivery_shipment_warehouse_name,
        item_ownership,
        manufacturer_part_code,
        organization_name,
        parent_product_category,
        product_brand,
        product_category,
        product_name,
        serial_number,
        sku,
        status,
        supplier_name,
        update_otd_reason,
        collection_reason,
        user_name,

        -- numerics
        item_assignment_sequence,

        -- booleans
        assigned_user_country_is_core,
        collection_shipment_warehouse_country_in_core_country,
        delivery_shipment_to_country_is_core,
        delivery_shipment_warehouse_country_in_core_country,
        express_delivery_requested,
        is_loaner,
        is_redistribution,
        is_refurbished,
        is_replacement,
        is_store_and_reuse,
        is_store_and_reuse_collection,
        is_store_and_reuse_delivery,
        is_substitution,
        was_new_starter_delivery,
        is_on_hold,

        -- dates
        collection_shipment_booked_on,
        collection_shipment_completed_on,
        collection_shipment_created_at,
        collection_shipment_scheduled_on,
        collection_shipment_with_courier_on,
        configured_at,
        created_at,
        delivered_on,
        delivery_pending_at,
        delivery_shipment_booked_on,
        delivery_shipment_completed_on,
        delivery_shipment_created_at,
        delivery_shipment_scheduled_on,
        delivery_shipment_with_courier_on,
        employee_start_date,
        latest_delivery_on,
        status_updated_at

    from {{ ref('stg_hofy_s3__assignments') }}

)

select * from final
