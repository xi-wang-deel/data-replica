-- fact_deel_it_collection_request_items.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        assignment_id,
        collection_request_id,
        collection_request_items_id,
        shipment_id,

        -- strings
        cardboard_box_packaging_status,
        form_set_at_times,
        manufacturer_packaging_status,
        missing_item,
        packaging_tracking_link,
        packaging_tracking_reference,
        shipment_labels_status,
        shipment_status

        -- numerics
            as form_sent_count,
        number_of_parcels_to_collect,

        -- booleans
        disabled,

        -- dates
        packaging_sent_to_user_date,
        shipment_completed_on

    from {{ ref('stg_hofy_s3__collection_request_items') }}

)

select * from final
