-- int_deel_it_delivered_before_start

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with users as (

    select
        id,
        employee_start_date
    from {{ ref('stg_deel_it_public__users') }}

),

assignments as (

    select
        id as assignment_id,
        user_id,
        delivery_pending_at,
        delivery_shipment_id
    from {{ ref('stg_deel_it_public__assignments') }}

),

shipments as (

    select
        id,
        completed_on
    from {{ ref('stg_deel_it_public__shipments') }}

),

final as (

    select
        assignments.assignment_id,
        case
            when users.employee_start_date >= assignments.delivery_pending_at
                then dateadd('day', -1, users.employee_start_date) >= shipments.completed_on
            else false
        end as was_delivered_before_start
    from assignments
        inner join users
            on assignments.user_id = users.id
        left join shipments
            on assignments.delivery_shipment_id = shipments.id

)

select * from final
