-- int_deel_it_collections

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with assignments as (

    select
        id as assignment_id,
        public_id as assignment_public_id,
        user_id,
        contract_id,
        item_id,
        organization_id,
        variant_id,
        rental_contract_id,
        original_rental_contract_id,
        collection_shipment_id,
        status as assignment_status,
        is_loaner,
        is_replacement,
        is_redistribution,
        is_store_and_reuse_collection,
        assignment_exception,
        collection_reason,
        assignment_notes
    from {{ ref('int_deel_it_assignments') }}

),

rental_contracts as (

    select
        id,
        contract_type,
        status
    from {{ ref('int_deel_it_rental_contracts') }}

),

items as (

    select
        id as item_id,
        serial_number,
        status,
        location,
        assigned_warehouse_id,
        assigned_hofy_warehouse_bin_id,
        ownership
    from {{ ref('stg_deel_it_public__items') }}

),

_inspections as (

    select
        assignment_id,
        status,
        pending_at,
        in_progress_at,
        completed_at,
        grade,
        row_number() over (
            partition by assignment_id
            order by completed_at desc
        ) as idx_inspection_completed_at_desc
    from {{ ref('int_deel_it_inspections') }}

),

inspections as (

    select
        assignment_id,
        status,
        pending_at,
        in_progress_at,
        completed_at,
        grade
    from _inspections
    where idx_inspection_completed_at_desc = 1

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
        from_country_is_core,
        updated_date
    from {{ ref('int_deel_it_shipments') }}

),

warehouses as (

    select
        warehouses.id as warehouse_id,
        warehouses.name as warehouse_name,
        hofy_warehouses.id as hofy_warehouse_id,
        hofy_warehouses.hofy_warehouse_type,
        hofy_warehouses.is_main_hofy_warehouse
    from {{ ref('stg_deel_it_public__warehouses') }} as warehouses
        left join {{ ref('stg_deel_it_public__hofy_warehouses') }} as hofy_warehouses
            on warehouses.hofy_warehouse_id = hofy_warehouses.id

),

hofy_warehouse_bins as (

    select
        id,
        hofy_warehouse_id,
        identifier
    from {{ ref('stg_deel_it_public__hofy_warehouse_bins') }}

),

variants as (

    select
        id as variant_id,
        sku,
        manufacturer_part_code,
        product_id,
        product_name,
        product_category
    from {{ ref('int_deel_it_variants') }}

),

organizations as (

    select
        id,
        name as organization_name,
        partner_organization_id
    from {{ ref('stg_deel_it_public__organizations') }}

),

users as (

    select
        user_id,
        user_name,
        is_offboarded,
        offboarded_at
    from {{ ref('int_deel_it_users') }}

),

final as (

    select
        assignments.assignment_id,
        assignments.assignment_public_id,
        assignments.assignment_status,
        shipments.shipment_id,
        shipments.shipment_public_id,
        shipments.status as shipment_status,
        assignments.organization_id,
        organizations.organization_name,
        partner_org.id as partner_organization_id,
        partner_org.organization_name as partner_organization_name,
        shipments.shipment_type,
        shipments.shipment_class,
        shipments.courier,
        shipments.courier_reference,
        assignments.collection_reason,
        assignments.assignment_exception,
        assignments.assignment_notes,
        assignments.is_loaner,
        assignments.is_replacement,
        assignments.is_redistribution,
        assignments.is_store_and_reuse_collection,
        shipments.created_at as shipment_created_on,
        shipments.booked_on as shipment_booked_on,
        shipments.with_courier_on as shipment_with_courier_on,
        shipments.completed_on as shipment_completed_on,
        shipments.from_country,
        shipments.from_country_name,
        shipments.from_country_region,
        shipments.from_country_is_core,
        shipments.warehouse_id,
        warehouses.warehouse_name,
        warehouses.hofy_warehouse_id,
        warehouses.hofy_warehouse_type,
        warehouses.is_main_hofy_warehouse,
        hofy_warehouse_bins.identifier as current_warehouse_bin_identifier,
        assignments.item_id,
        assignments.contract_id,
        rental_contracts.id as rental_contract_id,
        rental_contracts.contract_type as rental_contract_type,
        rental_contracts.status as rental_contract_status,
        variants.sku,
        variants.manufacturer_part_code,
        variants.product_name,
        variants.product_category,
        items.serial_number as item_serial_number,
        items.status as item_status,
        items.location as item_location,
        items.ownership as item_ownership,
        inspections.status as inspection_status,
        inspections.grade as inspection_grade,
        inspections.pending_at as inspection_pending_at,
        inspections.in_progress_at as inspection_in_progress_at,
        inspections.completed_at as inspection_completed_at,
        inspections.grade as latest_item_grade_on_inspection,  -- keep for backwards compatibility
        users.user_name,
        users.is_offboarded as is_user_offboarded,
        users.offboarded_at as user_offboarded_at,
        shipments.updated_date as shipment_updated_date
    from assignments
        left join shipments
            on assignments.collection_shipment_id = shipments.shipment_id
        left join rental_contracts
            on assignments.rental_contract_id = rental_contracts.id
        left join items
            on assignments.item_id = items.item_id
        left join warehouses
            on shipments.warehouse_id = warehouses.warehouse_id
        left join hofy_warehouse_bins
            on items.assigned_hofy_warehouse_bin_id = hofy_warehouse_bins.id
        left join variants
            on assignments.variant_id = variants.variant_id
        left join organizations
            on assignments.organization_id = organizations.id
        left join organizations as partner_org
            on organizations.partner_organization_id = partner_org.id
        left join users
            on assignments.user_id = users.user_id
        left join inspections
            on assignments.assignment_id = inspections.assignment_id
    where shipments.shipment_type = 'collection'  -- Filter to only collection assignments

)

select *
from final
