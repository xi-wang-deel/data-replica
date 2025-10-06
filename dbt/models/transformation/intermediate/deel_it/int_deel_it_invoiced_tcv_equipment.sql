-- int_deel_it_invoiced_tcv_equipment

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with invoice_entries as (

    select
        id as invoice_entry_id,
        rental_contract_id,
        purchase_contract_id,
        contract_addon_id,
        invoice_entry_type,
        invoice_time,
        organization_id,
        quantity,
        price_amount,
        price_currency,
        billing_entity_id,
        hofy_subsidiary_id
    from {{ ref('stg_deel_it_public__invoice_entries') }}

),

organizations as (

    select
        id,
        name as organization_name
    from {{ ref('stg_deel_it_public__organizations') }}

),

fx_rate as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

countries as (

    select
        country_code,
        country_name,
        country_region,
        is_hofy_core_country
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

rental_contracts as (

    select
        id,
        contract_id,
        billing_to_address_id
    from {{ ref('stg_deel_it_public__rental_contracts') }}

),

purchase_contracts as (

    select
        id,
        contract_id,
        billing_to_address_id
    from {{ ref('stg_deel_it_public__purchase_contracts') }}

),

addresses as (

    select
        id,
        country
    from {{ ref('stg_deel_it_public__addresses') }}

),

final as (

    select
        invoice_entries.invoice_entry_id,
        coalesce(rental_contracts.contract_id, purchase_contracts.contract_id) as contract_id,
        invoice_entries.rental_contract_id,
        invoice_entries.purchase_contract_id,
        invoice_entries.contract_addon_id,
        invoice_entries.invoice_entry_type as reporting_type,
        invoice_entries.invoice_time as reporting_date,
        invoice_entries.organization_id,
        organizations.organization_name,
        invoice_entries.quantity,
        invoice_entries.price_amount,
        invoice_entries.price_amount * invoice_entries.quantity as tcv,
        invoice_entries.price_currency,
        coalesce(fx_rate.apply_on, invoice_entries.invoice_time) as exchange_rate_date,
        coalesce(fx_rate.rate, 1) as exchange_rate_from_local_currency_to_gbp,
        round(
            (
                coalesce(fx_rate.rate, 1)
                * invoice_entries.price_amount
                * invoice_entries.quantity
            ),
            2
        ) as gbp_tcv,
        countries.country_code as country,
        countries.country_name,
        countries.country_region as region,
        countries.is_hofy_core_country as is_core,
        invoice_entries.billing_entity_id,
        billing_entities.billing_entity_name,
        invoice_entries.hofy_subsidiary_id,
        hofy_subsidiaries.hofy_subsidiary_name,
        null as initial_term
    from invoice_entries
        left join organizations
            on invoice_entries.organization_id = organizations.id
        left join billing_entities
            on invoice_entries.billing_entity_id = billing_entities.id
        left join rental_contracts
            on invoice_entries.rental_contract_id = rental_contracts.id
        left join purchase_contracts
            on invoice_entries.purchase_contract_id = purchase_contracts.id
        left join addresses
            on addresses.id = coalesce(
                rental_contracts.billing_to_address_id,
                purchase_contracts.billing_to_address_id
            )
        left join hofy_subsidiaries
            on invoice_entries.hofy_subsidiary_id = hofy_subsidiaries.id
        left join countries
            on countries.country_code = coalesce(
                addresses.country,
                hofy_subsidiaries.located_in
            )
        left join fx_rate
            on
                invoice_entries.invoice_time = fx_rate.apply_on
                and invoice_entries.price_currency = fx_rate.from_currency
                and fx_rate.to_currency = 'GBP'
    where
        -- exclude all invoice entry types we account for
        -- elsewhere or dont have a cogs model for
        (
            invoice_entries.invoice_entry_type not in (
                'rental',
                'purchase',
                'service_bundle',
                'extended_warranty',
                'mdm',
                'saas',
                'non_hofy_device_charge',
                'shipping',
                'store_and_reuse_fee',
                'clearance'
            )
            or (invoice_entries.invoice_entry_type = 'purchase' and invoice_entries.purchase_contract_id is null)
        )

)

select *
from final
