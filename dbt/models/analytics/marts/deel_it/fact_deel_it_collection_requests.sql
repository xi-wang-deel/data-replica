-- fact_deel_it_collection_requests.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        collection_shipment_id,
        collection_shipment_public_id,
        id,
        user_confirmed_address_id,
        warehouse_id,

        -- strings
        additional_notes,
        collection_shipment_class,
        collection_shipment_courier,
        collection_shipment_courier_reference,
        collection_shipment_status,
        form_link,
        form_sent_at_times,
        packaging_tracking_link,
        packaging_tracking_reference,
        pickup_country_code,
        pickup_country_name,
        pickup_country_region,
        shipment_labels_status,
        status,
        user_availability,
        warehouse_country_name,
        warehouse_country_region,
        warehouse_name,

        -- numerics
        form_sent_count,
        number_of_parcels_to_collect,
        user_availability_count,

        -- booleans
        can_use_drop_point,
        is_main_hofy_warehouse,
        was_cancelled,
        was_completed,
        was_escalated

        -- dates
            as collection_shipment_booked_on,
        collection_shipment_completed_on,
        collection_shipment_created_at,
        collection_shipment_scheduled_on,
        collection_shipment_with_courier_on,
        created_at,
        first_active_at,
        first_escalated_at,
        form_first_sent_at,
        form_last_opened_by_user_at,
        form_last_sent_at,
        last_cancelled_at,
        last_completed_at,
        packaging_sent_to_user_date,
        user_availability_1,
        user_availability_2,
        user_availability_3,
        user_availability_4

    from {{ ref('stg_hofy_s3__collection_requests') }}

)

select * from final
