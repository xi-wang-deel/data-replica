-- fact_deel_it_shipments.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with final as (

    select

        -- ids
        from_address_id,
        from_user_id,
        from_warehouse_id,
        id,
        public_id,
        shipment_tracking_external_id,
        to_address_id,
        to_user_id,
        to_warehouse_id,
        warehouse_id,

        -- strings
        courier,
        courier_reference,
        from_country,
        from_country_name,
        from_country_region,
        from_type,
        hofy_warehouse_type,
        last_shipment_tracking_update_location,
        last_shipment_tracking_update_message,
        last_shipment_tracking_update_status,
        shipment_class,
        shipment_tracking_provider,
        shipment_type,
        status,
        to_country,
        to_country_name,
        to_country_region,
        to_type,
        tracking_link,
        warehouse_country_name,
        warehouse_country_region,
        warehouse_name,
        assigned_user_name,

        -- numerics
        assignments_count,
        items_count,

        -- booleans
        from_country_is_core,
        is_hofy_warehouse,
        is_main_hofy_warehouse,
        is_warehouse_in_core_country,
        last_shipment_tracking_update_is_late,
        to_country_is_core,

        -- dates
        backorder_on,
        booked_on,
        completed_on,
        created_at,
        estimate_end_on,
        estimate_start_on,
        estimated_availability_end_on,
        estimated_availability_start_on,
        last_shipment_tracking_update_estimated_date_of_arrival,
        latest_with_courier_on,
        scheduled_on,
        shipment_tracking_created_at,
        shipment_tracking_updated_at,
        updated_date,
        with_courier_on

    from {{ ref('int_deel_it_shipments') }}

)

select * from final
