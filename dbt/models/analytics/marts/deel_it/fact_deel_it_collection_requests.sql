-- fact_deel_it_collection_requests.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with raw_requests as (

    select
        id,
        created_at,
        status,
        number_of_parcels_to_collect,
        can_use_drop_point,
        shipment_id,
        form_link,
        form_sent_count,
        form_sent_at_times,
        form_first_sent_at,
        form_last_sent_at,
        form_last_opened_by_user_at,
        shipment_labels_status,
        user_availability,
        user_availability_count,
        user_availability_1,
        user_availability_2,
        user_availability_3,
        user_availability_4,
        user_confirmed_address_id,
        additional_notes
    from {{ ref('stg_deel_it_public__collection_requests') }}

),

collection_statuses as (

    select
        id,
        collection_request_id,
        status,
        status_updated_at,
        row_number() over (
            partition by collection_request_id, status
            order by status_updated_at asc
        ) as idx_collection_status_asc,
        row_number() over (
            partition by collection_request_id, status
            order by status_updated_at desc
        ) as idx_collection_status_desc
    from {{ ref('stg_deel_it_public__collection_request_status_updates') }}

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
        public_id as shipment_public_id,
        shipment_type,
        status,
        shipment_class,
        courier,
        courier_reference,
        created_at,
        booked_on,
        scheduled_on,
        with_courier_on,
        completed_on,
        warehouse_id,
        from_country,
        from_country_name,
        from_country_region,
        from_country_is_core
    from {{ ref('int_deel_it_shipments') }}
    where shipment_type in ('collection', 'transfer')  -- Some when we transfer an item directly between users we still count this as a "collection" but the shipment type gets marked as "transfer". We have a clash in the meaning of names here.

),

addresses as (

    select
        id as address_id,
        country_code as pickup_country_code,
        country_name as pickup_country_name,
        region as pickup_country_region
    from {{ ref('int_deel_it_addresses') }}

),

warehouses as (

    select
        warehouse_id,
        warehouse_name,
        warehouse_country_name,
        warehouse_country_region,
        is_main_hofy_warehouse
    from {{ ref('int_deel_it_warehouses') }}

),

requests as (

    select
        raw_requests.id,
        raw_requests.created_at,
        raw_requests.status,
        active.status_updated_at as first_active_at,
        escalated.status_updated_at as first_escalated_at,
        cancelled.status_updated_at as last_cancelled_at,
        completed.status_updated_at as last_completed_at,
        coalesce(escalated.status_updated_at is not null, false) as was_escalated,
        coalesce(cancelled.status_updated_at is not null, false) as was_cancelled,
        coalesce(completed.status_updated_at is not null, false) as was_completed,
        raw_requests.number_of_parcels_to_collect,
        raw_requests.can_use_drop_point,
        raw_requests.form_link,
        raw_requests.form_sent_count,
        raw_requests.form_sent_at_times,
        raw_requests.form_first_sent_at,
        raw_requests.form_last_sent_at,
        raw_requests.form_last_opened_by_user_at,
        raw_requests.shipment_labels_status,
        raw_requests.user_availability,
        raw_requests.user_availability_count,
        raw_requests.user_availability_1,
        raw_requests.user_availability_2,
        raw_requests.user_availability_3,
        raw_requests.user_availability_4,
        raw_requests.user_confirmed_address_id,
        raw_requests.additional_notes,
        packaging.packaging_tracking_link,
        packaging.packaging_tracking_reference,
        packaging.packaging_sent_to_user_date,
        user_address.pickup_country_code,
        user_address.pickup_country_name,
        user_address.pickup_country_region,
        warehouses.warehouse_id,
        warehouses.warehouse_name,
        warehouses.warehouse_country_name,
        warehouses.warehouse_country_region,
        warehouses.is_main_hofy_warehouse,
        shipments.shipment_id as collection_shipment_id,
        shipments.shipment_public_id as collection_shipment_public_id,
        shipments.created_at as collection_shipment_created_at,
        shipments.booked_on as collection_shipment_booked_on,
        shipments.scheduled_on as collection_shipment_scheduled_on,
        shipments.with_courier_on as collection_shipment_with_courier_on,
        shipments.completed_on as collection_shipment_completed_on,
        shipments.status as collection_shipment_status,
        shipments.shipment_class as collection_shipment_class,
        shipments.courier as collection_shipment_courier,
        shipments.courier_reference as collection_shipment_courier_reference
    from raw_requests
        left join collection_statuses as active
            on
                raw_requests.id = active.collection_request_id
                and active.status = 'active'
                and active.idx_collection_status_asc = 1
        left join collection_statuses as escalated
            on
                raw_requests.id = escalated.collection_request_id
                and escalated.status = 'escalated'
                and escalated.idx_collection_status_asc = 1
        left join collection_statuses as cancelled
            on
                raw_requests.id = cancelled.collection_request_id
                and cancelled.status = 'cancelled'
                and cancelled.idx_collection_status_desc = 1
        left join collection_statuses as completed
            on
                raw_requests.id = completed.collection_request_id
                and completed.status = 'completed'
                and completed.idx_collection_status_desc = 1
        left join packaging
            on raw_requests.id = packaging.collection_request_id
        left join shipments
            on raw_requests.shipment_id = shipments.shipment_id
        left join addresses as user_address
            on raw_requests.user_confirmed_address_id = user_address.address_id
        left join warehouses
            on shipments.warehouse_id = warehouses.warehouse_id

),

final as (

    select
        -- ids
        id,
        collection_shipment_id,
        collection_shipment_public_id,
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
        was_escalated,

        -- dates
        user_availability_1,
        user_availability_2,
        user_availability_3,
        user_availability_4,

        -- timestamps
        collection_shipment_booked_on,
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
        packaging_sent_to_user_date

    from requests

)

select * from final
