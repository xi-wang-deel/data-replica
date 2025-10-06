-- fact_deel_it_collection_request_items.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with requests as (

    select
        id,
        shipment_id,
        number_of_parcels_to_collect,
        form_sent_at_times,
        form_sent_count,
        shipment_labels_status
    from {{ ref('stg_deel_it_public__collection_requests') }}

),

request_items as (

    select
        id,
        collection_request_id,
        assignment_id,
        missing_item,
        manufacturer_packaging_status,
        cardboard_box_packaging_status,
        disabled
    from {{ ref('stg_deel_it_public__collection_request_items') }}

),

packaging as (

    select
        collection_request_id,
        packaging_tracking_link,
        packaging_tracking_reference,
        packaging_sent_to_user_date
    from {{ ref('int_deel_it_collection_request_packaging') }}

),


shipments as (

    select
        id as shipment_id,
        status as shipment_status,
        completed_on as shipment_completed_on
    from {{ ref('int_deel_it_shipments') }}

),

collection_request_items as (

    select
        request_items.id as collection_request_items_id,
        request_items.assignment_id,
        request_items.missing_item,
        request_items.manufacturer_packaging_status,
        request_items.cardboard_box_packaging_status,
        request_items.disabled,
        request_items.collection_request_id,
        requests.number_of_parcels_to_collect,
        requests.form_sent_count,
        requests.form_sent_at_times,
        requests.shipment_labels_status,
        packaging.packaging_tracking_link,
        packaging.packaging_tracking_reference,
        packaging.packaging_sent_to_user_date,
        requests.shipment_id,
        shipments.shipment_status,
        shipments.shipment_completed_on
    from request_items
        left join requests
            on request_items.collection_request_id = requests.id
        left join packaging
            on
                request_items.collection_request_id
                = packaging.collection_request_id
        left join shipments
            on requests.shipment_id = shipments.shipment_id

),

final as (

    select

        -- ids
        assignment_id,
        collection_request_id,
        collection_request_items_id,
        shipment_id,

        -- strings
        cardboard_box_packaging_status,
        to_json(form_sent_at_times) as form_set_at_times,
        manufacturer_packaging_status,
        missing_item,
        packaging_tracking_link,
        packaging_tracking_reference,
        shipment_labels_status,
        shipment_status,

        -- numerics
        form_sent_count,
        number_of_parcels_to_collect,

        -- booleans
        disabled,

        -- dates
        packaging_sent_to_user_date,
        shipment_completed_on

    from collection_request_items

)

select * from final
