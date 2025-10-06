-- stg_hofy_s3__collection_request_items.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_collection_request_items') }}

),

final as (

    select
        "assignment_id" as assignment_id,
        "cardboard_box_packaging_status" as cardboard_box_packaging_status,
        "collection_request_id" as collection_request_id,
        "collection_request_items_id" as collection_request_items_id,
        "disabled" as disabled,
        "form_sent_count" as form_sent_count,
        "form_set_at_times" as form_set_at_times,
        "manufacturer_packaging_status" as manufacturer_packaging_status,
        "missing_item" as missing_item,
        "number_of_parcels_to_collect" as number_of_parcels_to_collect,
        "packaging_sent_to_user_date" as packaging_sent_to_user_date,
        "packaging_tracking_link" as packaging_tracking_link,
        "packaging_tracking_reference" as packaging_tracking_reference,
        "shipment_completed_on" as shipment_completed_on,
        "shipment_id" as shipment_id,
        "shipment_labels_status" as shipment_labels_status,
        "shipment_status" as shipment_status

    from source

)

select * from final
