-- int_deel_it_orders

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_orders as (

    select
        public_id as order_id,
        user_id,
        decision_at as ordered_at,
        is_manager_order,
        was_request_partially_approved,
        was_request_fully_approved,
        delivery_address_id,
        residence_address_id,
        delivery_fee_amount,
        delivery_fee_currency,
        express_delivery_fee_amount,
        express_delivery_fee_currency
    from {{ ref('int_deel_it_requests') }}
    where
        was_request_partially_approved
        or was_request_fully_approved

),

deliveries as (

    select
        order_id,
        item_id,
        assignment_id,
        was_valid_otd_assignment,
        was_on_time_delivery,
        to_country_region,
        to_country_is_core
    from {{ ref('int_deel_it_deliveries') }}

),

order_otifs as (

    select
        order_id,
        to_country_region,
        to_country_is_core,
        min(
            case
                when not was_valid_otd_assignment
                    then true
                else was_on_time_delivery
            end
        ) as was_otif
    from deliveries
    group by order_id, to_country_region, to_country_is_core

),

happy_orders as (

    select
        raw_orders.order_id,
        order_otifs.was_otif,
        order_otifs.to_country_region,
        order_otifs.to_country_is_core
    from raw_orders
        left join order_otifs
            on raw_orders.order_id = order_otifs.order_id
    where raw_orders.ordered_at >= date('2023-03-01')  -- Before this we have missing request items so cant compute

),

final as (

    select
        raw_orders.order_id,
        raw_orders.user_id,
        raw_orders.ordered_at,
        raw_orders.is_manager_order,
        raw_orders.was_request_partially_approved,
        raw_orders.was_request_fully_approved,
        raw_orders.delivery_address_id,
        raw_orders.residence_address_id,
        raw_orders.delivery_fee_amount,
        raw_orders.delivery_fee_currency,
        raw_orders.express_delivery_fee_amount,
        raw_orders.express_delivery_fee_currency,
        happy_orders.to_country_region,
        happy_orders.to_country_is_core,
        happy_orders.was_otif
    from raw_orders
        left join happy_orders
            on raw_orders.order_id = happy_orders.order_id

)

select * from final
