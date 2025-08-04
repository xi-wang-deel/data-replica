-- int_deel_it_original_rental_contracts_tcv

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with rental_contracts as (

    select
        id,
        original_rental_contract_id,
        contract_id,
        initial_rental_term,
        price_currency,
        price_amount,
        invoice_exchange_rate_date,
        invoice_exchange_rate_from_local_currency_to_gbp,
        total_contract_initial_value_amount,
        total_contract_initial_value_gbp,
        discount_amount,
        total_contract_discount_amount,
        payment_schema,
        organization_id,
        billing_entity_id,
        billing_to_address_id,
        hofy_subsidiary_id,
        contract_created_date,
        contract_type,
        status,
        has_full_credit_note,
        has_prior_chain_entry_full_credit_note
    from {{ ref('int_deel_it_rental_contracts') }}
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
        rental_contracts.contract_id,
        rental_contracts.original_rental_contract_id as rental_contract_id,
        null as purchase_contract_id,
        null as contract_addon_id,
        rental_contracts.contract_type as reporting_type,
        rental_contracts.contract_created_date as reporting_date,
        rental_contracts.organization_id,
        organizations.organization_name,
        rental_contracts.initial_rental_term as quantity,
        rental_contracts.payment_schema,
        rental_contracts.price_amount,
        rental_contracts.total_contract_initial_value_amount as tcv,
        rental_contracts.total_contract_discount_amount as tcv_discount,
        rental_contracts.price_currency,
        rental_contracts.invoice_exchange_rate_date as exchange_rate_date,
        rental_contracts.invoice_exchange_rate_from_local_currency_to_gbp as exchange_rate_from_local_currency_to_gbp,
        rental_contracts.total_contract_initial_value_gbp as gbp_tcv,
        countries.country_code as country,
        countries.country_name,
        countries.region,
        countries.is_core,
        rental_contracts.billing_entity_id,
        billing_entities.billing_entity_name,
        rental_contracts.hofy_subsidiary_id,
        hofy_subsidiaries.hofy_subsidiary_name,
        rental_contracts.initial_rental_term as initial_term
    from rental_contracts
        left join organizations
            on rental_contracts.organization_id = organizations.id
        left join addresses
            on rental_contracts.billing_to_address_id = addresses.id
        left join countries
            on addresses.country = countries.country_code
        left join billing_entities
            on rental_contracts.billing_entity_id = billing_entities.id
        left join hofy_subsidiaries
            on rental_contracts.hofy_subsidiary_id = hofy_subsidiaries.id
    where
        (  -- We want only the first contract in each chain, UNLESS its because there was change of payment terms. In this case we would get a credit note that offsets the TCV, so we need both entries.
            rental_contracts.id = rental_contracts.original_rental_contract_id
            or
            rental_contracts.has_prior_chain_entry_full_credit_note
        )

)

select *
from final
