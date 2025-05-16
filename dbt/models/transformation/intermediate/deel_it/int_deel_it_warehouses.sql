-- int_deel_it_warehouses

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_warehouses as (

    select
        id,
        address_id,
        hofy_warehouse_id,
        name
    from {{ ref ('stg_deel_it_public__warehouses') }}

),

hofy_warehouses as (

    select
        id,
        hofy_warehouse_type,
        is_main_hofy_warehouse
    from {{ ref('stg_deel_it_public__hofy_warehouses') }}

),

countries as (

    select
        country_code,
        country_name,
        country_region,
        is_hofy_core_country
    from {{ ref('stg_seeds__core_countries_deel_it') }}

),

addresses as (

    select
        address_to_country.id as address_id,
        countries.country_code,
        countries.country_name,
        countries.country_region,
        countries.is_hofy_core_country
    from {{ ref('stg_deel_it_public__addresses') }} as address_to_country
        left join countries
            on address_to_country.country = countries.country_code

),

warehouses as (

    select
        raw_warehouses.id as warehouse_id,
        raw_warehouses.address_id,
        raw_warehouses.hofy_warehouse_id,
        raw_warehouses.name as warehouse_name,
        addresses.country_code as warehouse_country_code,
        addresses.country_name as warehouse_country_name,
        addresses.country_region as warehouse_country_region,
        addresses.is_hofy_core_country as is_warehouse_in_core_country,
        coalesce(raw_warehouses.hofy_warehouse_id is not null, false) as is_hofy_warehouse,
        hofy_warehouses.hofy_warehouse_type,
        coalesce(hofy_warehouses.is_main_hofy_warehouse, false) as is_main_hofy_warehouse
    from raw_warehouses
        left join hofy_warehouses
            on raw_warehouses.hofy_warehouse_id = hofy_warehouses.id
        left join addresses
            on raw_warehouses.address_id = addresses.address_id

)

select * from warehouses
