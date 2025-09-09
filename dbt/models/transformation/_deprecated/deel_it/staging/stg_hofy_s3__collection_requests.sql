-- stg_hofy_s3__collection_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_collection_requests') }}

),

final as (

    select
        "additional_notes" as additional_notes,
        "can_use_drop_point" as can_use_drop_point,
        "collection_shipment_booked_on" as collection_shipment_booked_on,
        "collection_shipment_class" as collection_shipment_class,
        "collection_shipment_completed_on" as collection_shipment_completed_on,
        "collection_shipment_courier" as collection_shipment_courier,
        "collection_shipment_courier_reference" as collection_shipment_courier_reference,
        "collection_shipment_created_at" as collection_shipment_created_at,
        "collection_shipment_id" as collection_shipment_id,
        "collection_shipment_public_id" as collection_shipment_public_id,
        "collection_shipment_scheduled_on" as collection_shipment_scheduled_on,
        "collection_shipment_status" as collection_shipment_status,
        "collection_shipment_with_courier_on" as collection_shipment_with_courier_on,
        "created_at" as created_at,
        "first_active_at" as first_active_at,
        "first_escalated_at" as first_escalated_at,
        "form_first_sent_at" as form_first_sent_at,
        "form_last_opened_by_user_at" as form_last_opened_by_user_at,
        "form_last_sent_at" as form_last_sent_at,
        "form_link" as form_link,
        "form_sent_at_times" as form_sent_at_times,
        "form_sent_count" as form_sent_count,
        "id" as id,
        "is_main_hofy_warehouse" as is_main_hofy_warehouse,
        "last_cancelled_at" as last_cancelled_at,
        "last_completed_at" as last_completed_at,
        "number_of_parcels_to_collect" as number_of_parcels_to_collect,
        "packaging_sent_to_user_date" as packaging_sent_to_user_date,
        "packaging_tracking_link" as packaging_tracking_link,
        "packaging_tracking_reference" as packaging_tracking_reference,
        "pickup_country_code" as pickup_country_code,
        "pickup_country_name" as pickup_country_name,
        "pickup_country_region" as pickup_country_region,
        "shipment_labels_status" as shipment_labels_status,
        "status" as status,
        "user_availability" as user_availability,
        "user_availability_1" as user_availability_1,
        "user_availability_2" as user_availability_2,
        "user_availability_3" as user_availability_3,
        "user_availability_4" as user_availability_4,
        "user_availability_count" as user_availability_count,
        "user_confirmed_address_id" as user_confirmed_address_id,
        "warehouse_country_name" as warehouse_country_name,
        "warehouse_country_region" as warehouse_country_region,
        "warehouse_id" as warehouse_id,
        "warehouse_name" as warehouse_name,
        "was_cancelled" as was_cancelled,
        "was_completed" as was_completed,
        "was_escalated" as was_escalated

    from source

)

select * from final
