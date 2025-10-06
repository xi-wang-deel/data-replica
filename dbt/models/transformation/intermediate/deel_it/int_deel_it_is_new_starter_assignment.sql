-- int_deel_it_is_new_starter_assignment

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
        delivery_pending_at
    from {{ ref('stg_deel_it_public__assignments') }}

),

final as (

    select
        assignments.assignment_id,
        (
            users.employee_start_date is not null
            and users.employee_start_date >= assignments.delivery_pending_at
        ) as was_new_starter_delivery
    from assignments
        left join users
            on assignments.user_id = users.id

)

select *
from final
