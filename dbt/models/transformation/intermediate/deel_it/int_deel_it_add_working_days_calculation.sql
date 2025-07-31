-- int_deel_it_add_working_days_calculation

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
        user_id,
        delivery_shipment_id,
        delivery_pending_at,
        delivery_address_id
    from {{ ref('stg_deel_it_public__assignments') }}
    where delivery_shipment_id is not null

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
        raw_assignments.assignment_id,
        countries.is_hofy_core_country,
        raw_assignments.delivery_pending_at,
        cast(raw_assignments.delivery_pending_at as date) as order_date,
        case when countries.is_hofy_core_country = true then 5 else 8 end as sla_target_days_v2,
        10 as sla_target_days_v3
    from raw_assignments
        inner join addresses
            on raw_assignments.delivery_address_id = addresses.id
        inner join countries
            on addresses.country = countries.country_code

),

calendar_left as (

    select
        date_day,
        idx_week_days
    from {{ ref('int_deel_it_calender') }}

),

calendar_right as (

    select
        date_day,
        idx_week_days
    from {{ ref('int_deel_it_calender') }}
    where is_week_day = 1

),

working_days_calculation as (

    select
        delivery_slas.assignment_id,
        delivery_slas.order_date,
        delivery_slas.sla_target_days_v2,
        delivery_slas.sla_target_days_v3,
        calendar_right.date_day as date_plus_working_days
    from delivery_slas
    inner join calendar_left
        on calendar_left.date_day = delivery_slas.order_date
    inner join calendar_right
        on calendar_right.idx_week_days
        = calendar_left.idx_week_days + delivery_slas.sla_target_days_v2

),

final as (

    select
        assignment_id,
        order_date,
        sla_target_days_v2,
        sla_target_days_v3,
        date_plus_working_days
    from working_days_calculation

)

select * from final 