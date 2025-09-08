-- fact_deel_it_collections.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
) }}

with final as (

    select

        -- ids
        assignment_id,
        assignment_public_id,
        contract_id,
        hofy_warehouse_id,
        item_id,
        organization_id,
        partner_organization_id,
        rental_contract_id,
        shipment_id,
        shipment_public_id,
        warehouse_id,

        -- strings
        assignment_exception,
        assignment_notes,
        assignment_status,
        collection_reason,
        courier,
        courier_reference,
        current_warehouse_bin_identifier,
        from_country,
        from_country_name,
        from_country_region,
        hofy_warehouse_type,
        inspection_grade,
        inspection_status,
        item_location,
        item_ownership,
        item_serial_number,
        item_status,
        latest_item_grade_on_inspection,
        manufacturer_part_code,
        organization_name,
        partner_organization_name,
        product_category,
        product_name,
        rental_contract_status,
        rental_contract_type,
        shipment_class,
        shipment_status,
        shipment_type,
        sku,
        warehouse_name,

        -- numerics

        -- booleans
        from_country_is_core,
        is_loaner,
        is_main_hofy_warehouse,
        is_redistribution,
        is_replacement,
        is_store_and_reuse_collection,
        is_user_offboarded,

        -- dates
        inspection_completed_at,
        inspection_in_progress_at,
        inspection_pending_at,
        shipment_booked_on,
        shipment_completed_on,
        shipment_created_on,
        shipment_updated_date,
        shipment_with_courier_on,
        user_offboarded_at

    from {{ ref('int_deel_it_collections') }}

)

select * from final
