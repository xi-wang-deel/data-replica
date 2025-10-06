-- int_deel_it_orders_advance_notice_days

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

-- Logic for this is documented here: https://www.notion.so/hofy/On-Time-Delivery-OTD-ae6b6157ae864a718f89a64de9272d5e?pvs=4

with raw_assignments as (

    select
        id as assignment_id,
        user_id,
        delivery_shipment_id,
        delivery_pending_at,
        delivery_address_id
    from {{ ref('stg_deel_it_public__assignments') }}
    where delivery_shipment_id is not null

),

shipments as (

    select
        id as shipment_id,
        completed_on as delivered_on
    from {{ ref('stg_deel_it_public__shipments') }}

),

assignments as (

    select
        raw_assignments.assignment_id,
        raw_assignments.delivery_pending_at,
        shipments.delivered_on,
        raw_assignments.user_id,
        raw_assignments.delivery_address_id,
        extract(dayofweek from raw_assignments.delivery_pending_at) as delivery_pending_dayofweek,
        extract(dayofweek from shipments.delivered_on) as delivered_on_dayofweek
    from raw_assignments
        left join shipments
            on raw_assignments.delivery_shipment_id = shipments.shipment_id

),

users as (

    select
        id,
        employee_start_date
    from {{ ref('stg_deel_it_public__users') }}

),

addresses as (

    select
        id,
        country
    from {{ ref('stg_deel_it_public__addresses') }}

),

countries as (

    select
        country_code,
        is_hofy_core_country
    from {{ ref('stg_seeds__core_countries_deel_it') }}

),

delivery_slas as (

    select
        assignments.assignment_id,
        countries.is_hofy_core_country,
        assignments.delivery_pending_at,
        cast(assignments.delivery_pending_at as date) as order_date,
        assignments.delivery_pending_dayofweek,
        assignments.delivered_on,
        assignments.delivered_on_dayofweek,
        case when countries.is_hofy_core_country = true then 5 else 8 end as sla_target_days_v2,
        10 as sla_target_days_v3
    from assignments
        inner join addresses
            on assignments.delivery_address_id = addresses.id
        inner join countries
            on addresses.country = countries.country_code

),

delivery_targets_v1 as (

    select
        delivery_slas.assignment_id,
        dateadd(
            'day',
            case
                when delivery_slas.is_hofy_core_country = true
                    then
                        delivery_slas.sla_target_days_v2
                        + 2
                        - case when delivery_slas.delivery_pending_dayofweek = 1 then 2 else 0 end
                        - case when delivery_slas.delivered_on_dayofweek = 7 then 1 else 0 end
                else
                    delivery_slas.sla_target_days_v2
                    + 4
                    - case when delivery_slas.delivery_pending_dayofweek in (1, 2, 3) then 2 else 0 end
                    - case when delivery_slas.delivered_on_dayofweek = 7 then 1 else 0 end
            end,
            delivery_slas.delivery_pending_at
        ) as sla_target_date_v1
    from delivery_slas

),

delivery_targets_v2 as (

    select
        assignment_id,
        date_plus_working_days as sla_target_date_v2
    from {{ ref('int_deel_it_add_working_days_calculation') }}

),

delivery_targets_v3 as (

    select
        assignment_id,
        date_plus_working_days as sla_target_date_v3
    from {{ ref('int_deel_it_add_working_days_calculation') }}

),

final as (

    select
        assignments.assignment_id,
        assignments.delivery_pending_at,
        assignments.delivery_pending_dayofweek,
        assignments.delivered_on,
        assignments.delivered_on_dayofweek,
        delivery_slas.order_date,
        delivery_slas.is_hofy_core_country,
        delivery_slas.sla_target_days_v2,
        delivery_slas.sla_target_days_v3,
        delivery_slas.sla_target_days_v3 as sla_target_days,
        delivery_targets_v1.sla_target_date_v1,
        delivery_targets_v2.sla_target_date_v2,
        delivery_targets_v3.sla_target_date_v3,
        coalesce(
            users.employee_start_date is not null
            and users.employee_start_date > delivery_targets_v1.sla_target_date_v1, false
        ) as was_advance_notice_v1,
        coalesce(
            users.employee_start_date is not null
            and users.employee_start_date > delivery_targets_v2.sla_target_date_v2, false
        ) as was_advance_notice_v2,
        coalesce(
            users.employee_start_date is not null
            and users.employee_start_date > delivery_targets_v3.sla_target_date_v3, false
        ) as was_advance_notice_v3
    from assignments
        inner join users
            on assignments.user_id = users.id
        inner join delivery_slas
            on assignments.assignment_id = delivery_slas.assignment_id
        inner join delivery_targets_v1
            on assignments.assignment_id = delivery_targets_v1.assignment_id
        inner join delivery_targets_v2
            on assignments.assignment_id = delivery_targets_v2.assignment_id
        inner join delivery_targets_v3
            on assignments.assignment_id = delivery_targets_v3.assignment_id

)

select * from final
