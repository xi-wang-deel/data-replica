-- fact_deel_it_assignments.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
) }}

with raw_assignments as (

    select * from {{ ref('int_deel_it_assignments') }}

),

shipments as (

    select
        id,
        public_id,
        shipment_type,
        status,
        created_at,
        booked_on,
        scheduled_on,
        with_courier_on,
        completed_on,
        to_country_is_core,
        warehouse_name,
        warehouse_country_name,
        warehouse_country_region,
        is_warehouse_in_core_country
    from {{ ref('int_deel_it_shipments') }}

),

variants as (

    select
        id,
        sku,
        manufacturer_part_code,
        product_name,
        product_brand,
        product_category,
        parent_product_category,
        is_refurbished
    from {{ ref('int_deel_it_variants') }}

),

users as (

    select
        user_id,
        user_name,
        country_code as assigned_user_country_code,
        country_name as assigned_user_country_name,
        region as assigned_user_region,
        is_core as assigned_user_country_is_core
    from {{ ref('int_deel_it_users') }}

),

assignments as (

    select
        raw_assignments.id,
        raw_assignments.public_id,
        raw_assignments.created_at,
        raw_assignments.contract_id,
        raw_assignments.rental_contract_id,
        raw_assignments.original_rental_contract_id,
        raw_assignments.delivery_pending_at,
        raw_assignments.item_id,
        raw_assignments.serial_number,
        raw_assignments.item_ownership,
        raw_assignments.organization_id,
        raw_assignments.organization_name,
        raw_assignments.user_id,
        users.user_name,
        raw_assignments.employee_start_date,
        raw_assignments.status,
        raw_assignments.status_updated_at,
        raw_assignments.latest_delivery_on,
        raw_assignments.update_otd_reason,
        raw_assignments.delivered_on,
        raw_assignments.express_delivery_requested,
        raw_assignments.is_loaner,
        raw_assignments.is_replacement,
        raw_assignments.is_redistribution,
        raw_assignments.is_store_and_reuse_collection,
        raw_assignments.is_store_and_reuse_delivery,
        raw_assignments.is_store_and_reuse,
        raw_assignments.is_on_hold,
        raw_assignments.assignment_exception,
        raw_assignments.variant_id,
        raw_assignments.delivery_shipment_id,
        delivery_shipments.public_id as delivery_shipment_public_id,
        raw_assignments.delivery_address_id,
        raw_assignments.item_assignment_sequence,
        raw_assignments.was_new_starter_delivery,
        raw_assignments.collection_reason,
        delivery_shipments.shipment_type as delivery_shipment_type,
        delivery_shipments.status as delivery_shipment_status,
        delivery_shipments.created_at as delivery_shipment_created_at,
        delivery_shipments.booked_on as delivery_shipment_booked_on,
        delivery_shipments.scheduled_on as delivery_shipment_scheduled_on,
        delivery_shipments.with_courier_on as delivery_shipment_with_courier_on,
        delivery_shipments.completed_on as delivery_shipment_completed_on,
        delivery_shipments.to_country_is_core as delivery_shipment_to_country_is_core,
        delivery_shipments.warehouse_name as delivery_shipment_warehouse_name,
        delivery_shipments.warehouse_country_name as delivery_shipment_warehouse_country_name,
        delivery_shipments.warehouse_country_region as delivery_shipment_warehouse_country_region,
        delivery_shipments.is_warehouse_in_core_country as delivery_shipment_warehouse_country_in_core_country,
        collection_shipments.public_id as collection_shipment_public_id,
        collection_shipments.shipment_type as collection_shipment_type,
        collection_shipments.status as collection_shipment_status,
        collection_shipments.created_at as collection_shipment_created_at,
        collection_shipments.booked_on as collection_shipment_booked_on,
        collection_shipments.scheduled_on as collection_shipment_scheduled_on,
        collection_shipments.with_courier_on as collection_shipment_with_courier_on,
        collection_shipments.completed_on as collection_shipment_completed_on,
        collection_shipments.warehouse_name as collection_shipment_warehouse_name,
        collection_shipments.warehouse_country_name as collection_shipment_warehouse_country_name,
        collection_shipments.warehouse_country_region as collection_shipment_warehouse_country_region,
        collection_shipments.is_warehouse_in_core_country as collection_shipment_warehouse_country_in_core_country,
        raw_assignments.configuration_status,
        raw_assignments.configured_at,
        variants.sku,
        variants.manufacturer_part_code,
        variants.product_name,
        variants.product_brand,
        variants.product_category,
        variants.parent_product_category,
        variants.is_refurbished,
        users.assigned_user_country_code,
        users.assigned_user_country_name,
        users.assigned_user_region,
        users.assigned_user_country_is_core,
        raw_assignments.is_substitution,
        raw_assignments.assignment_notes,
        raw_assignments.supplier_name,
        raw_assignments.public_item_id
    from raw_assignments
        left join shipments as delivery_shipments
            on raw_assignments.delivery_shipment_id = delivery_shipments.id
        left join shipments as collection_shipments
            on raw_assignments.collection_shipment_id = collection_shipments.id
        left join variants
            on raw_assignments.variant_id = variants.id
        left join users
            on raw_assignments.user_id = users.user_id

),

final as (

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

    from assignments

)

select * from final
