-- int_deel_it_on_time_deliveries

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
        update_otd_reason
    from {{ ref('stg_deel_it_public__assignments') }}

),

advance_notices as (

    select
        assignment_id,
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

final as (

    select
        raw_assignments.id as assignment_id,
        case
            when advance_notices.was_advance_notice_v1
                then delivered_before_start.was_delivered_before_start
            else elapsed_days.delivery_elapsed_working_days <= 10
        end as was_on_time_delivery_v1,
        case
            when advance_notices.was_advance_notice_v2
                then delivered_before_start.was_delivered_before_start
            else elapsed_days.delivery_elapsed_working_days <= 10
        end as was_on_time_delivery_v2,
        case
            when advance_notices.was_advance_notice_v3
                then delivered_before_start.was_delivered_before_start
            else elapsed_days.delivery_elapsed_working_days <= 10
        end as was_on_time_delivery_v3,
        not coalesce((
            raw_assignments.update_otd_reason is not null
            and raw_assignments.update_otd_reason in ('custom_to_order', 'customer_request', 'bulk_order')
        ), false) as was_otd_invalidated
    from raw_assignments
        left join advance_notices
            on raw_assignments.id = advance_notices.assignment_id
        left join delivered_before_start
            on raw_assignments.id = delivered_before_start.assignment_id
        left join elapsed_days
            on raw_assignments.id = elapsed_days.assignment_id

)

select * from final
