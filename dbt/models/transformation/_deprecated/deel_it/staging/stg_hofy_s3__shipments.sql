-- stg_hofy_s3__shipments.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_shipments') }}

),

final as (

    select
        "backorder_on" as backorder_on,
        "booked_on" as booked_on,
        "completed_on" as completed_on,
        "courier" as courier,
        "courier_reference" as courier_reference,
        "created_at" as created_at,
        "estimate_end_on" as estimate_end_on,
        "estimate_start_on" as estimate_start_on,
        "estimated_availability_end_on" as estimated_availability_end_on,
        "estimated_availability_start_on" as estimated_availability_start_on,
        "from_address_id" as from_address_id,
        "from_country" as from_country,
        "from_country_is_core" as from_country_is_core,
        "from_country_name" as from_country_name,
        "from_country_region" as from_country_region,
        "from_type" as from_type,
        "from_user_id" as from_user_id,
        "from_warehouse_id" as from_warehouse_id,
        "hofy_warehouse_type" as hofy_warehouse_type,
        "id" as id,
        "is_hofy_warehouse" as is_hofy_warehouse,
        "is_main_hofy_warehouse" as is_main_hofy_warehouse,
        "is_warehouse_in_core_country" as is_warehouse_in_core_country,
        "last_shipment_tracking_update_estimated_date_of_arrival" as last_shipment_tracking_update_estimated_date_of_arrival,
        "last_shipment_tracking_update_is_late" as last_shipment_tracking_update_is_late,
        "last_shipment_tracking_update_location" as last_shipment_tracking_update_location,
        "last_shipment_tracking_update_message" as last_shipment_tracking_update_message,
        "last_shipment_tracking_update_status" as last_shipment_tracking_update_status,
        "latest_with_courier_on" as latest_with_courier_on,
        "public_id" as public_id,
        "scheduled_on" as scheduled_on,
        "shipment_class" as shipment_class,
        "shipment_tracking_created_at" as shipment_tracking_created_at,
        "shipment_tracking_external_id" as shipment_tracking_external_id,
        "shipment_tracking_provider" as shipment_tracking_provider,
        "shipment_tracking_updated_at" as shipment_tracking_updated_at,
        "shipment_type" as shipment_type,
        "status" as status,
        "to_address_id" as to_address_id,
        "to_country" as to_country,
        "to_country_is_core" as to_country_is_core,
        "to_country_name" as to_country_name,
        "to_country_region" as to_country_region,
        "to_type" as to_type,
        "to_user_id" as to_user_id,
        "to_warehouse_id" as to_warehouse_id,
        "tracking_link" as tracking_link,
        "updated_date" as updated_date,
        "warehouse_country_name" as warehouse_country_name,
        "warehouse_country_region" as warehouse_country_region,
        "warehouse_id" as warehouse_id,
        "warehouse_name" as warehouse_name,
        "with_courier_on" as with_courier_on

    from source

)

select * from final
