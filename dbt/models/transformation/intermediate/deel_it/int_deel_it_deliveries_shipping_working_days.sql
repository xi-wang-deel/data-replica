-- int_deel_it_deliveries_shipping_working_days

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

raw_deliveries as (

    select
        assignment_id,
        order_date,
        with_courier_on
    from {{ ref('int_deel_it_deliveries') }}

),

working_days_calculation as (

    select
        raw_deliveries.assignment_id,
        (
            calendar_right.idx_week_days
            - calendar_left.idx_week_days
        ) as count_working_days
    from raw_deliveries
        inner join calendar as calendar_left
            on calendar_left.date_day = cast(raw_deliveries.order_date as date)
        inner join calendar as calendar_right
            on calendar_right.date_day = cast(raw_deliveries.with_courier_on as date)

),

final as (

    select
        assignment_id,
        count_working_days as working_days_from_order_date_to_with_courier_on
    from working_days_calculation

)

select * from final
