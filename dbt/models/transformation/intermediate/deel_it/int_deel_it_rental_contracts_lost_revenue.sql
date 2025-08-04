-- int_deel_it_rental_contracts_lost_revenue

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
        contract_id,
        billing_to_address_id,
        contract_type,
        price_amount,
        price_currency,
        status,
        ended_on,
        rental_length,
        organization_id,
        billing_entity_id,
        hofy_subsidiary_id,
        is_main
    from {{ ref('stg_deel_it_public__rental_contracts') }}

),

contracts as (

    select
        id,
        created_at,
        initial_rental_term
    from {{ ref('int_deel_it_contracts') }}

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

fx_rate as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

early_ended_contracts as (

    select
        contract_id,
        cast(
            max(
                case when is_main = true then ended_on end
            )
            as date
        ) as contract_ended_on,
        min(id) as original_rental_contract_id,
        sum(rental_length) as contract_rental_length
    from rental_contracts
    where
        status = 'ended'
        and is_main = true
        and contract_type = 'rental'
    group by contract_id

),

lost_months as (

    select
        early_ended_contracts.contract_id,
        early_ended_contracts.original_rental_contract_id,
        cast(contracts.created_at as date) as contract_created_at,
        cast(early_ended_contracts.contract_ended_on as date) as contract_ended_on,
        early_ended_contracts.contract_rental_length,
        contracts.initial_rental_term,
        early_ended_contracts.contract_rental_length - contracts.initial_rental_term as lost_months
    from early_ended_contracts
        left join contracts
            on early_ended_contracts.contract_id = contracts.id
    where
        early_ended_contracts.contract_rental_length - contracts.initial_rental_term < 0

),

final as (

    select
        null as invoice_entry_id,
        lost_months.contract_id,
        lost_months.original_rental_contract_id as rental_contract_id,
        null as purchase_contract_id,
        null as contract_addon_id,
        'early_rental_end' as reporting_type,
        lost_months.contract_ended_on as reporting_date,
        rental_contracts.organization_id,
        organizations.organization_name,
        lost_months.lost_months as quantity,
        'invoiced' as payment_schema,
        rental_contracts.price_amount,
        rental_contracts.price_amount * lost_months.lost_months as tcv,
        rental_contracts.price_currency,
        coalesce(fx_rate.apply_on, lost_months.contract_created_at) as exchange_rate_date,
        coalesce(fx_rate.rate, 1) as exchange_rate_from_local_currency_to_gbp,
        round(
            (
                coalesce(fx_rate.rate, 1)
                * rental_contracts.price_amount
                * lost_months.lost_months
            ),
            2
        ) as gbp_tcv,
        countries.country_code as country,
        countries.country_name,
        countries.region,
        countries.is_core,
        rental_contracts.billing_entity_id,
        billing_entities.billing_entity_name,
        rental_contracts.hofy_subsidiary_id,
        hofy_subsidiaries.hofy_subsidiary_name,
        null as initial_term
    from lost_months
        left join rental_contracts
            on lost_months.original_rental_contract_id = rental_contracts.id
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
        left join fx_rate
            on
                fx_rate.apply_on = cast(lost_months.contract_created_at as date)
                and rental_contracts.price_currency = fx_rate.from_currency
                and fx_rate.to_currency = 'GBP'

)

select *
from final
