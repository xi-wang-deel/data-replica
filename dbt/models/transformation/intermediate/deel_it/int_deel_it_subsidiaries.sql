-- int_deel_it_subsidiaries

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_hofy_subsidiaries as (

    select
        id,
        hofy_subsidiary_name,
        located_in
    from {{ ref('stg_deel_it_public__hofy_subsidiaries') }}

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
        raw_hofy_subsidiaries.id,
        raw_hofy_subsidiaries.hofy_subsidiary_name,
        countries.country_code,
        countries.country_name,
        countries.region,
        countries.is_core
    from raw_hofy_subsidiaries
        left join countries
            on raw_hofy_subsidiaries.located_in = countries.country_code

)

select *
from final
