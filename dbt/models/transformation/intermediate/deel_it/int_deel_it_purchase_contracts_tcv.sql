-- int_deel_it_purchase_contracts_tcv

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with purchase_contracts as (

    select
        id,
        contract_id,
        pending_on,
        organization_id,
        price_amount,
        purchase_price_gbp,
        exchange_rate_from_local_currency_to_gbp,
        discount_amount,
        price_currency,
        billing_entity_id,
        hofy_subsidiary_id,
        billing_to_address_id,
        payment_schema
    from {{ ref('int_deel_it_purchase_contracts') }}
    where status != 'cancelled'

),

organizations as (

    select
        id,
        name as organization_name
    from {{ ref('stg_deel_it_public__organizations') }}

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
        country_name,
        country_region as region,
        is_hofy_core_country as is_core
    from {{ ref('stg_seeds__core_countries_deel_it') }}

),

billing_entities as (

    select
        id,
        billing_entity_name
    from {{ ref('stg_deel_it_public__billing_entities') }}

),

hofy_subsidiaries as (

    select
        id,
        hofy_subsidiary_name,
        located_in
    from {{ ref('stg_deel_it_public__hofy_subsidiaries') }}

),

final as (

    select
        null as invoice_entry_id,
        purchase_contracts.contract_id,
        null as rental_contract_id,
        purchase_contracts.id as purchase_contract_id,
        null as contract_addon_id,
        'purchase' as reporting_type,
        cast(purchase_contracts.pending_on as date) as reporting_date,
        purchase_contracts.organization_id,
        organizations.organization_name,
        purchase_contracts.payment_schema,
        1 as quantity,
        purchase_contracts.price_amount,
        purchase_contracts.price_amount as tcv,
        purchase_contracts.discount_amount as tcv_discount,
        purchase_contracts.price_currency,
        purchase_contracts.pending_on as exchange_rate_date,
        purchase_contracts.exchange_rate_from_local_currency_to_gbp,
        purchase_contracts.purchase_price_gbp as gbp_tcv,
        countries.country_code as country,
        countries.country_name,
        countries.region,
        countries.is_core,
        purchase_contracts.billing_entity_id,
        billing_entities.billing_entity_name,
        purchase_contracts.hofy_subsidiary_id,
        hofy_subsidiaries.hofy_subsidiary_name,
        null as initial_term
    from purchase_contracts
        left join organizations
            on purchase_contracts.organization_id = organizations.id
        left join addresses
            on purchase_contracts.billing_to_address_id = addresses.id
        left join countries
            on addresses.country = countries.country_code
        left join billing_entities
            on purchase_contracts.billing_entity_id = billing_entities.id
        left join hofy_subsidiaries
            on purchase_contracts.hofy_subsidiary_id = hofy_subsidiaries.id

)

select *
from final
