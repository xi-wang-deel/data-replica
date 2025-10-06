-- int_deel_it_deliveries_elapsed_working_days

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_assignments as (

    select
        id as assignment_id,
        delivery_shipment_id,
        delivery_pending_at,
        datediff('day', delivery_pending_at, current_date()) as calendar_days_since_order
    from {{ ref('stg_deel_it_public__assignments') }}

),

shipments as (

    select
        id,
        completed_on
    from {{ ref('stg_deel_it_public__shipments') }}

),

assignments as (

    select
        raw_assignments.assignment_id,
        raw_assignments.delivery_pending_at,
        raw_assignments.calendar_days_since_order,
        shipments.completed_on as delivered_on
    from raw_assignments
        left join shipments
            on raw_assignments.delivery_shipment_id = shipments.id

),

working_days_calculation as (

    select
        assignment_id,
        delivery_elapsed_working_days
    from {{ ref('int_deel_it_working_days_calculation') }}

),

final as (

    select
        assignments.assignment_id,
        assignments.delivery_pending_at,
        assignments.delivered_on,
        assignments.calendar_days_since_order,
        working_days_calculation.delivery_elapsed_working_days
    from assignments
        left join working_days_calculation
            on assignments.assignment_id = working_days_calculation.assignment_id

)

select * from final
