-- int_deel_it_delivery_outcomes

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
        assignment_type,
        delivery_pending_at,
        assignment_exception,
        item_id,
        organization_name,
        delivery_shipment_id
    from {{ ref('int_deel_it_assignments') }}

),

shipments as (

    select
        id,
        completed_on,
        status as shipment_status
    from {{ ref('int_deel_it_shipments') }}

),

items as (

    select
        id as item_id,
        variant_id
    from {{ ref('stg_deel_it_public__items') }}

),

variants as (

    select
        id as variant_id,
        manufacturer_part_code
    from {{ ref('int_deel_it_variants') }}

),

advance_notices as (

    select
        assignment_id,
        sla_target_date_v1,
        sla_target_date_v2,
        sla_target_date_v3,
        was_advance_notice_v1,
        was_advance_notice_v2,
        was_advance_notice_v3
    from {{ ref('int_deel_it_orders_advance_notice_days') }}

),

delivered_before_start as (

    select
        assignment_id,
        was_delivered_before_start
    from {{ ref('int_deel_it_delivered_before_start') }}

),

elapsed_days as (

    select
        assignment_id,
        delivery_elapsed_working_days
    from {{ ref('int_deel_it_deliveries_elapsed_working_days') }}

),

on_time_deliveries as (

    select
        assignment_id,
        was_on_time_delivery_v1,
        was_on_time_delivery_v2,
        was_on_time_delivery_v3,
        was_otd_invalidated
    from {{ ref('int_deel_it_on_time_deliveries') }}

),

customer_promises as (

    select
        assignment_id,
        was_customer_promise
    from {{ ref('int_deel_it_customer_promise') }}

),

final as (

    select
        assignments.assignment_id,
        advance_notices.sla_target_date_v1,
        advance_notices.sla_target_date_v2,
        advance_notices.sla_target_date_v3,
        advance_notices.was_advance_notice_v1,
        advance_notices.was_advance_notice_v2,
        advance_notices.was_advance_notice_v3,
        delivered_before_start.was_delivered_before_start,
        elapsed_days.delivery_elapsed_working_days,
        on_time_deliveries.was_on_time_delivery_v1,
        on_time_deliveries.was_on_time_delivery_v2,
        on_time_deliveries.was_on_time_delivery_v3,
        customer_promises.was_customer_promise,
        coalesce(
            on_time_deliveries.was_otd_invalidated = true
            and assignments.assignment_type = 'standard'
            and assignments.delivery_pending_at <= shipments.completed_on
            and (
                assignments.assignment_exception not in ('other', 'lost_in_transit')
                or assignments.assignment_exception is null
            )
            and (
                variants.manufacturer_part_code != 'cto'
                or variants.manufacturer_part_code is null
            )
            and assignments.organization_name not like '%hofy%'
            and assignments.organization_name not like '%widget%'
            and shipments.shipment_status = 'completed', false
        ) as was_valid_otd_assignment
    from assignments
        left join shipments
            on assignments.delivery_shipment_id = shipments.id
        left join items
            on assignments.item_id = items.item_id
        left join variants
            on items.variant_id = variants.variant_id
        left join advance_notices
            on assignments.assignment_id = advance_notices.assignment_id
        left join delivered_before_start
            on assignments.assignment_id = delivered_before_start.assignment_id
        left join elapsed_days
            on assignments.assignment_id = elapsed_days.assignment_id
        left join on_time_deliveries
            on assignments.assignment_id = on_time_deliveries.assignment_id
        left join customer_promises
            on assignments.assignment_id = customer_promises.assignment_id
    order by shipments.completed_on desc

)

select * from final
