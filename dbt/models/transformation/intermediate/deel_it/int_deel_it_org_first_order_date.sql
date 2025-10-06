-- int_deel_it_org_first_order_date

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with rentals as (

    select
        organization_id,
        min(pending_on) as first_order
    from {{ ref('stg_deel_it_public__rental_contracts') }}
    where status != 'cancelled'
    group by organization_id

),

purchases as (

    select
        organization_id,
        min(pending_on) as first_order
    from {{ ref('stg_deel_it_public__purchase_contracts') }}
    where status != 'cancelled'
    group by organization_id

),

equipment_orders as (

    select
        organization_id,
        first_order
    from rentals
    union all
    select
        organization_id,
        first_order
    from purchases

),

first_order_dates as (

    select
        organization_id,
        min(first_order) as first_order_date
    from equipment_orders
    group by organization_id

),

final as (

    select
        organization_id,
        first_order_date,
        dateadd(
            month,
            3,
            first_order_date
        ) as first_order_plus_3_months
    from first_order_dates

)

select *
from final
