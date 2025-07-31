-- int_deel_it_working_days_calculation

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with calendar as (

    select
        date_day,
        idx_week_days
    from {{ ref('int_deel_it_calender') }}

),

raw_assignments as (

    select
        id as assignment_id,
        delivery_shipment_id,
        delivery_pending_at
    from {{ ref('stg_deel_it_public__assignments') }}

),

shipments as (

    select
        id,
        completed_on
    from {{ ref('stg_deel_it_public__shipments') }}

),

assignments_with_dates as (

    select
        raw_assignments.assignment_id,
        raw_assignments.delivery_pending_at,
        shipments.completed_on as delivered_on
    from raw_assignments
        left join shipments
            on raw_assignments.delivery_shipment_id = shipments.id

),

working_days_calculation as (

    select
        assignments_with_dates.assignment_id,
        assignments_with_dates.delivery_pending_at,
        assignments_with_dates.delivered_on,
        (
            calendar_right.idx_week_days
            - calendar_left.idx_week_days
        ) as count_working_days
    from assignments_with_dates
        inner join calendar as calendar_left
            on calendar_left.date_day = cast(assignments_with_dates.delivery_pending_at as date)
        inner join calendar as calendar_right
            on calendar_right.date_day = cast(assignments_with_dates.delivered_on as date)

),

final as (

    select
        assignment_id,
        delivery_pending_at,
        delivered_on,
        count_working_days as delivery_elapsed_working_days
    from working_days_calculation

)

select * from final 