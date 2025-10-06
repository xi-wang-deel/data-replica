-- int_deel_it_customer_promise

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
        user_id,
        variant_id,
        delivery_shipment_id,
        delivery_pending_at,
        latest_delivery_on,
        update_otd_reason,
        assignment_type,
        assignment_exception,
        status
    from {{ ref('stg_deel_it_public__assignments') }}

),

users as (

    select
        id,
        organization_id,
        employee_start_date
    from {{ ref('stg_deel_it_public__users') }}

),

shipments as (

    select
        id,
        status,
        completed_on
    from {{ ref('stg_deel_it_public__shipments') }}

),

variants as (

    select
        id,
        manufacturer_part_code
    from {{ ref('stg_deel_it_public__variants') }}

),

promises_kept as (

    select
        assignments.assignment_id,
        true as was_customer_promise
    from assignments
        inner join users
            on assignments.user_id = users.id
        left join shipments
            on assignments.delivery_shipment_id = shipments.id
        left join variants
            on assignments.variant_id = variants.id
    where
        shipments.completed_on is not null
        and assignments.assignment_type = 'standard'
        and (
            assignments.assignment_exception is null
            or assignments.assignment_exception not in (
                'lost_in_transit',
                'other'
            )
        )
        and (assignments.status != 'cancelled' or assignments.status is null)
        and users.organization_id not in (
            '73881eed-8e2c-4ea2-b239-d27f54c4e5fc' -- old id 188
            -- we did filter on id 223 but it's not longer in our orgs table
        )
        and shipments.status = 'completed'
        and (variants.manufacturer_part_code is null or variants.manufacturer_part_code != 'CTO')
        and (
            assignments.update_otd_reason is null
            or assignments.update_otd_reason not in (
                'custom_to_order', 'customer_request', 'bulk_orders', 'inventory'
            )
        )
        and (
            (
                assignments.latest_delivery_on is null
                and (
                    datediff('day', assignments.delivery_pending_at, shipments.completed_on) <= 10
                    or shipments.completed_on <= users.employee_start_date
                )
            )
            or
            (
                shipments.completed_on <= assignments.latest_delivery_on
                or shipments.completed_on <= users.employee_start_date
            )
        )

),

final as (

    select
        assignments.assignment_id,
        coalesce(promises_kept.was_customer_promise, false) as was_customer_promise
    from assignments
        left join promises_kept
            on assignments.assignment_id = promises_kept.assignment_id

)

select * from final
