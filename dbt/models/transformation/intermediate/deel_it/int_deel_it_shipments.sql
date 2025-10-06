-- int_deel_it_shipments

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_shipments as (

    select
        id,
        public_id,
        created_at,
        booked_on,
        scheduled_on,
        with_courier_on,
        latest_with_courier_on,
        completed_on,
        estimate_start_on,
        estimate_end_on,
        backorder_on,
        purchase_order_id,
        estimated_availability_start_on,
        estimated_availability_end_on,
        status,
        from_user_id,
        from_address_id,
        to_user_id,
        to_address_id,
        shipment_class,
        courier,
        courier_reference,
        from_type,
        to_type,
        from_warehouse_id,
        to_warehouse_id,
        coalesce(from_warehouse_id, to_warehouse_id) as warehouse_id,  -- DEBT: Maintain backwards compatibility. This remains valid until we have a type that permits warehouse to warehouse shipments.
        case
            when from_type = 'supplier' and to_type = 'with_user' then 'dropshipping'
            when from_type = 'with_user' and to_type = 'with_user' then 'transfer'
            when from_type = 'with_user' and to_type = 'hofy_warehouse' then 'collection'
            when from_type = 'with_user' and to_type = 'organization_warehouse' then 'collection'
            when from_type = 'hofy_warehouse' and to_type = 'with_user' then 'delivery'
            when from_type = 'organization_warehouse' and to_type = 'with_user' then 'delivery'
            else 'not_supported'
        end as shipment_type,
        updated_date,
        tracking_link,
        assigned_user_id
    from {{ ref('stg_deel_it_public__shipments') }}

),

countries as (

    select
        country_code,
        country_name,
        country_region,
        is_hofy_core_country
    from {{ ref('stg_seeds__core_countries_deel_it') }}

),

addresses as (

    select
        address_to_country.id as address_id,
        address_to_country.state,
        countries.country_code,
        countries.country_name,
        countries.country_region,
        countries.is_hofy_core_country
    from {{ ref('stg_deel_it_public__addresses') }} as address_to_country
        left join countries
            on address_to_country.country = countries.country_code

),

warehouses as (

    select
        warehouse_id,
        address_id,
        hofy_warehouse_id,
        warehouse_name,
        warehouse_country_code,
        warehouse_country_name,
        warehouse_country_region,
        is_warehouse_in_core_country,
        is_hofy_warehouse,
        hofy_warehouse_type,
        is_main_hofy_warehouse
    from {{ ref('int_deel_it_warehouses') }}

),

shipment_trackings as (

    select
        id,
        created_at,
        shipment_id,
        external_id,
        provider,
        last_shipment_tracking_update_id,
        row_number() over (
            partition by shipment_id
            order by created_at desc
        ) as idx_shipment_tracking_reverse_seq
    from {{ ref('stg_deel_it_public__shipment_trackings') }}

),

shipment_tracking_updates as (

    select
        id,
        updated_at,
        estimated_date_of_arrival,
        status,
        message,
        location,
        is_late
    from {{ ref('stg_deel_it_public__shipment_tracking_updates') }}

),

assignments as (

    select
        id,
        item_id,
        delivery_shipment_id,
        collection_shipment_id
    from {{ ref('stg_deel_it_public__assignments') }}

),

assignments_exploded as (

    -- create one row per (shipment_id, item_id) whether the assignment is a delivery or a collection
    select
        delivery_shipment_id as shipment_id,
        item_id
    from {{ ref('stg_deel_it_public__assignments') }}
    where delivery_shipment_id is not null

    union all

    select
        collection_shipment_id as shipment_id,
        item_id
    from {{ ref('stg_deel_it_public__assignments') }}
    where collection_shipment_id is not null

),

assignments_counts as (

    select
        shipment_id,
        count(*) as assignment_count,
        count(item_id) as item_count
    from assignments_exploded
    group by shipment_id

),

admin_assigned as (
    select
        admin_id,
        full_name
    from {{ ref('stg_deel_it_public__admins') }}
),

shipments as (

    select
        raw_shipments.id,
        raw_shipments.public_id,
        raw_shipments.shipment_type,
        raw_shipments.status,
        raw_shipments.purchase_order_id is not null as is_purchase_order_shipment,
        raw_shipments.purchase_order_id,
        raw_shipments.from_type,
        raw_shipments.to_type,
        raw_shipments.from_user_id,
        coalesce(
            raw_shipments.from_address_id,
            from_warehouses.address_id
        ) as from_address_id,
        raw_shipments.to_user_id,
        coalesce(
            raw_shipments.to_address_id,
            to_warehouses.address_id
        ) as to_address_id,
        from_addresses.country_code as from_country,
        from_addresses.country_name as from_country_name,
        from_addresses.state as from_country_state,
        from_addresses.country_region as from_country_region,
        from_addresses.is_hofy_core_country as from_country_is_core,
        to_addresses.country_code as to_country,
        to_addresses.country_name as to_country_name,
        to_addresses.state as to_country_state,
        to_addresses.country_region as to_country_region,
        to_addresses.is_hofy_core_country as to_country_is_core,
        raw_shipments.from_warehouse_id,
        raw_shipments.to_warehouse_id,
        raw_shipments.warehouse_id,
        warehouses.warehouse_name,
        warehouses.warehouse_country_code,
        warehouses.warehouse_country_name,
        warehouses.warehouse_country_region,
        warehouses.is_warehouse_in_core_country,
        warehouses.hofy_warehouse_type,
        warehouses.is_hofy_warehouse,
        warehouses.is_main_hofy_warehouse,
        raw_shipments.shipment_class,
        raw_shipments.courier,
        raw_shipments.courier_reference,
        raw_shipments.tracking_link,
        raw_shipments.created_at,
        raw_shipments.booked_on,
        raw_shipments.with_courier_on,
        raw_shipments.completed_on,
        raw_shipments.latest_with_courier_on,
        raw_shipments.estimate_start_on,
        raw_shipments.estimate_end_on,
        raw_shipments.backorder_on,
        raw_shipments.estimated_availability_start_on,
        raw_shipments.estimated_availability_end_on,
        raw_shipments.scheduled_on,
        case
            when raw_shipments.shipment_type is null then 'No Shipment'
            when raw_shipments.shipment_type = 'dropshipping' then 'Dropshipping'
            when warehouses.is_main_hofy_warehouse then 'Hofy Warehouse - ' || warehouses.warehouse_country_region
            else 'Not Main Hofy Warehouse - ' || warehouses.warehouse_country_region
        end as shipment_warehouse_type,
        raw_shipments.updated_date,
        coalesce(raw_shipments.backorder_on is not null, false) as is_backorder,
        shipment_trackings.provider as shipment_tracking_provider,
        shipment_trackings.external_id as shipment_tracking_external_id,
        shipment_trackings.created_at as shipment_tracking_created_at,
        shipment_tracking_updates.updated_at as shipment_tracking_updated_at,
        shipment_tracking_updates.estimated_date_of_arrival as last_shipment_tracking_update_estimated_date_of_arrival,
        shipment_tracking_updates.status as last_shipment_tracking_update_status,
        shipment_tracking_updates.message as last_shipment_tracking_update_message,
        shipment_tracking_updates.location as last_shipment_tracking_update_location,
        shipment_tracking_updates.is_late as last_shipment_tracking_update_is_late,
        admin_assigned.full_name as assigned_user_name,
        coalesce(assignments_counts.assignment_count, 0) as assignments_count,
        coalesce(assignments_counts.item_count, 0) as items_count -- this only populates once the assignment has been sent to end user/warehouse
    from raw_shipments
        left join warehouses
            on raw_shipments.warehouse_id = warehouses.warehouse_id
        left join warehouses as from_warehouses
            on raw_shipments.from_warehouse_id = from_warehouses.warehouse_id
        left join shipment_trackings
            on
                raw_shipments.id = shipment_trackings.shipment_id
                and shipment_trackings.idx_shipment_tracking_reverse_seq = 1
        left join shipment_tracking_updates
            on shipment_trackings.last_shipment_tracking_update_id = shipment_tracking_updates.id
        left join addresses as from_addresses
            on from_addresses.address_id = coalesce(
                raw_shipments.from_address_id,
                from_warehouses.address_id
            )
        left join warehouses as to_warehouses
            on raw_shipments.to_warehouse_id = to_warehouses.warehouse_id
        left join addresses as to_addresses
            on to_addresses.address_id = coalesce(
                raw_shipments.to_address_id,
                to_warehouses.address_id
            )
        left join admin_assigned
            on raw_shipments.assigned_user_id = admin_assigned.admin_id
        left join assignments_counts
            on raw_shipments.id = assignments_counts.shipment_id
    where
        raw_shipments.status != 'cancelled'

)

select * from shipments
