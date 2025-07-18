-- int_deel_it_addresses

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with addresses as (

    select
        id,
        state,
        country
    from {{ ref('stg_deel_it_public__addresses') }}

),

countries as (

    select
        country_code,
        country_name,
        country_region as region,
        is_hofy_core_country as is_core
    from {{ ref('stg_seeds__core_countries_deel_it') }}

),

final as (

    select
        addresses.id,
        addresses.state,
        countries.country_code,
        countries.country_name,
        countries.region,
        countries.is_core
    from addresses
        left join countries
            on addresses.country = countries.country_code

)

select *
from final
