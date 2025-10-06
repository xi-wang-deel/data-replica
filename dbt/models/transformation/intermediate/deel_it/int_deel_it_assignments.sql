-- int_deel_it_assignments

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_assignments as (

    select
        id,
        public_id,
        created_at,
        assignment_type,
        contract_id,
        rental_contract_id,
        original_rental_contract_id,
        delivery_pending_at,
        latest_delivery_on,
        update_otd_reason,
        item_id,
        user_id,
        status,
        status_updated_at,
        assignment_type = 'loaner' as is_loaner,
        assignment_type = 'replacement' as is_replacement,
        assignment_type = 'redistribution' as is_redistribution,
        is_store_and_reuse_collection,
        is_store_and_reuse_delivery,
        collection_reason,
        assignment_exception,
        variant_id,
        delivery_shipment_id,
        delivery_address_id,
        collection_shipment_id,
        is_on_hold,
        row_number() over (
            partition by contract_id, rental_contract_id
            order by created_at
        ) as item_assignment_sequence,
        row_number() over (
            partition by contract_id, rental_contract_id
            order by created_at desc
        ) as item_assignment_sequence_reversed,
        row_number() over (
            partition by contract_id
            order by created_at desc
        ) as contract_assignment_sequence_reversed,
        row_number() over (
            partition by delivery_shipment_id, coalesce(rental_contract_id, contract_id)
            order by created_at asc
        ) as idx_shipment_assignments
    from {{ ref('stg_deel_it_public__assignments') }}
    where status != 'cancelled'

),

_inspections as (

    select
        assignment_id,
        grade as item_grade_on_inspection,
        id as item_inspection_id,
        row_number() over (
            partition by assignment_id
            order by status_updated_at desc
        ) as idx_inspection_seq_desc
    from {{ ref('stg_deel_it_public__inspections') }}

),

inspections as (

    select
        _inspections.assignment_id,
        _inspections.item_grade_on_inspection,
        _inspections.item_inspection_id
    from _inspections
    where _inspections.idx_inspection_seq_desc = 1

),

orders as (

    select
        assignment_id,
        express_delivery_requested,
        order_id,
        organization_approved_order_sequence,
        user_approved_order_sequence,
        organization_user_first_order_sequence
    from {{ ref('int_deel_it_order_items') }}

),

users as (

    select
        id,
        employee_start_date
    from {{ ref('stg_deel_it_public__users') }}

),

contracts as (

    select
        id as contract_id,
        organization_id,
        contract_type
    from {{ ref('stg_deel_it_public__contracts') }}

),

organizations as (

    select
        id as organization_id,
        name as organization_name
    from {{ ref('stg_deel_it_public__organizations') }}

),

purchase_contracts as (

    select
        id as purchase_contract_id,
        contract_id,
        variant_id
    from {{ ref('stg_deel_it_public__purchase_contracts') }}

),

rental_contracts as (

    select
        id as rental_contract_id,
        variant_id
    from {{ ref('stg_deel_it_public__rental_contracts') }}

),

new_starter_assignments as (

    select
        assignment_id,
        was_new_starter_delivery
    from {{ ref('int_deel_it_is_new_starter_assignment') }}

),

item_shipment_sequence as (

    select
        id as assignment_id,
        row_number() over (
            partition by item_id
            order by created_at
        ) as idx_item_shipments
    from raw_assignments
    where delivery_shipment_id is not null

),

shipments as (

    select
        id as shipment_id,
        completed_on
    from {{ ref('stg_deel_it_public__shipments') }}

),

configurations as (

    select
        assignment_id,
        status as configuration_status,
        configured_at
    from {{ ref('stg_deel_it_public__assignment_configurations') }}

),

notes as (

    select
        id,
        created_at,
        note
    from {{ ref('stg_deel_it_public__notes') }}

),

notes_assignments as (

    select
        notes_assignments.assignment_id,
        listagg(cast(notes.created_at as date) || ' : ' || notes.note, ', ') as assignment_notes
    from {{ ref('stg_deel_it_public__notes_assignments') }} as notes_assignments
        left join notes
            on notes_assignments.note_id = notes.id
    group by notes_assignments.assignment_id

),

items as (

    select
        id,
        purchase_order_item_id,
        ownership,
        serial_number,
        public_id as public_item_id
    from {{ ref('stg_deel_it_public__items') }}

),

purchase_order_items as (

    select
        id,
        supplier_name
    from {{ ref('int_deel_it_purchase_order_items') }}

),

final as (

    select
        raw_assignments.id,
        orders.order_id,
        raw_assignments.public_id,
        raw_assignments.contract_id,
        contracts.contract_type,
        raw_assignments.assignment_type,
        raw_assignments.created_at,
        raw_assignments.rental_contract_id,
        purchase_contracts.purchase_contract_id,
        raw_assignments.original_rental_contract_id,
        raw_assignments.delivery_pending_at,
        raw_assignments.latest_delivery_on,
        raw_assignments.update_otd_reason,
        raw_assignments.item_id,
        items.serial_number,
        items.ownership as item_ownership,
        raw_assignments.user_id,
        users.employee_start_date,
        organizations.organization_id,
        organizations.organization_name,
        raw_assignments.is_on_hold,
        raw_assignments.status,
        raw_assignments.status_updated_at,
        raw_assignments.is_loaner,
        raw_assignments.is_replacement,
        raw_assignments.is_redistribution,
        raw_assignments.is_store_and_reuse_collection,
        raw_assignments.is_store_and_reuse_delivery,
        greatest(
            raw_assignments.is_store_and_reuse_collection,
            raw_assignments.is_store_and_reuse_delivery
        ) as is_store_and_reuse,
        raw_assignments.collection_reason,
        raw_assignments.assignment_exception,
        inspections.item_grade_on_inspection,
        inspections.item_inspection_id,
        configurations.configuration_status,
        configurations.configured_at,
        raw_assignments.variant_id,
        coalesce(
            rental_contracts.variant_id,
            purchase_contracts.variant_id,
            raw_assignments.variant_id
        ) as contract_variant_id,
        raw_assignments.variant_id != coalesce(
            rental_contracts.variant_id,
            purchase_contracts.variant_id,
            raw_assignments.variant_id
        ) as is_substitution,
        raw_assignments.delivery_shipment_id,
        raw_assignments.delivery_address_id,
        raw_assignments.collection_shipment_id,
        raw_assignments.item_assignment_sequence,
        raw_assignments.item_assignment_sequence_reversed,
        raw_assignments.contract_assignment_sequence_reversed,
        raw_assignments.idx_shipment_assignments,
        item_shipment_sequence.idx_item_shipments,
        new_starter_assignments.was_new_starter_delivery,
        orders.express_delivery_requested,
        orders.organization_approved_order_sequence,
        orders.user_approved_order_sequence,
        orders.organization_user_first_order_sequence,
        delivery_shipments.completed_on as delivered_on,
        delivery_shipments.completed_on is not null as was_ever_delivered,
        notes_assignments.assignment_notes,
        purchase_order_items.supplier_name,
        items.public_item_id
    from raw_assignments
        left join orders
            on raw_assignments.id = orders.assignment_id
        left join contracts
            on raw_assignments.contract_id = contracts.contract_id
        left join purchase_contracts
            on raw_assignments.contract_id = purchase_contracts.contract_id
        left join rental_contracts
            on raw_assignments.rental_contract_id = rental_contracts.rental_contract_id
        left join new_starter_assignments
            on raw_assignments.id = new_starter_assignments.assignment_id
        left join users
            on raw_assignments.user_id = users.id
        left join organizations
            on contracts.organization_id = organizations.organization_id
        left join item_shipment_sequence
            on raw_assignments.id = item_shipment_sequence.assignment_id
        left join inspections
            on raw_assignments.id = inspections.assignment_id
        left join configurations
            on raw_assignments.id = configurations.assignment_id
        left join shipments as delivery_shipments
            on raw_assignments.delivery_shipment_id = delivery_shipments.shipment_id
        left join notes_assignments
            on raw_assignments.id = notes_assignments.assignment_id
        left join items
            on raw_assignments.item_id = items.id
        left join purchase_order_items
            on items.purchase_order_item_id = purchase_order_items.id

)

select *
from final
