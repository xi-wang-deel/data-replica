-- int_deel_it_contract_to_user_location

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with contracts as (

    select id as contract_id
    from {{ ref('stg_deel_it_public__contracts') }}

),

deliveries as (

    select
        contract_id,
        user_id,
        to_country,
        to_country_state,
        to_country_name,
        to_country_region,
        to_country_is_core
    from {{ ref('int_deel_it_deliveries') }}
    where contract_delivery_reverse_sequence = 1

),

users as (

    select
        user_id,
        country_code,
        country_name,
        state,
        region,
        is_core
    from {{ ref('int_deel_it_users') }}

),

final as (

    select
        contracts.contract_id,
        coalesce(
            users.country_code,
            deliveries.to_country
        ) as contract_location_country_code,
        coalesce(
            users.country_name,
            deliveries.to_country_name
        ) as contract_location_country_name,
        coalesce(
            users.state,
            deliveries.to_country_state
        ) as contract_location_state_name,
        coalesce(
            users.region,
            deliveries.to_country_region
        ) as contract_location_region,
        coalesce(
            users.is_core,
            deliveries.to_country_is_core
        ) as contract_location_is_core
    from contracts
        left join deliveries
            on contracts.contract_id = deliveries.contract_id
        left join users
            on deliveries.user_id = users.user_id

)

select * from final
