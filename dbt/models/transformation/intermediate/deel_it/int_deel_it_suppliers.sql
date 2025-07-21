-- int_deel_it_suppliers

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_suppliers as (

    select
        id,
        name as supplier_name,
        supplier_type,
        created_at,
        legal_name,
        payment_term,
        primary_currency,
        allowed_currencies,
        credit_limit_amount,
        unlimited_credit,
        countries,
        hofy_subsidiary_id,
        billing_address_id
    from {{ ref('stg_deel_it_public__suppliers') }}

),

countries as (

    select
        country_code,
        country_name
    from {{ ref('stg_seeds__core_countries_deel_it') }}

),

addresses as (

    select
        address_to_country.id as address_id,
        countries.country_code,
        countries.country_name
    from {{ ref('stg_deel_it_public__addresses') }} as address_to_country
        left join countries
            on address_to_country.country = countries.country_code

),

final as (

    select
        raw_suppliers.id,
        raw_suppliers.supplier_name,
        raw_suppliers.supplier_type,
        raw_suppliers.created_at,
        raw_suppliers.legal_name,
        raw_suppliers.payment_term,
        raw_suppliers.primary_currency,
        raw_suppliers.allowed_currencies,
        raw_suppliers.credit_limit_amount,
        raw_suppliers.unlimited_credit,
        raw_suppliers.countries,
        raw_suppliers.billing_address_id,
        addresses.country_code as supplier_billing_country_code,
        addresses.country_name as supplier_billing_country_name
    from raw_suppliers
        left join addresses
            on raw_suppliers.billing_address_id = addresses.address_id

)

select *
from final
