-- int_deel_it_contract_addons

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with contract_addons as (

    select
        id,
        active_on,
        addon_type,
        addon_id,
        is_premium,
        rental_contract_id,
        purchase_contract_id,
        management_contract_id,
        payment_schema,
        price_amount,
        price_currency,
        duration,
        discount
    from {{ ref('stg_deel_it_public__contract_addons') }}

),

addon_meta as (

    select
        id,
        name,
        addon_type,
        target,
        is_premium,
        is_public
    from {{ ref('stg_deel_it_public__addons') }}

),

addon_discounts as (

    select
        addon_id,
        durations,
        payment_schemas,
        discount_percent
    from {{ ref('stg_deel_it_public__addon_discounts') }}

),

rental_contracts as (

    select
        id,
        pending_on,
        contract_id,
        status,
        organization_id,
        billing_to_address_id,
        billing_entity_id,
        hofy_subsidiary_id
    from {{ ref('stg_deel_it_public__rental_contracts') }}

),

purchase_contracts as (

    select
        id,
        pending_on,
        contract_id,
        status,
        organization_id,
        billing_to_address_id,
        billing_entity_id,
        hofy_subsidiary_id
    from {{ ref('stg_deel_it_public__purchase_contracts') }}

),

management_contracts as (

    select
        id,
        pending_on,
        contract_id,
        status,
        organization_id,
        billing_to_address_id,
        billing_entity_id,
        hofy_subsidiary_id
    from {{ ref('stg_deel_it_public__management_contracts') }}

),

contracts as (

    select
        id,
        created_date,
        rental_term
    from {{ ref('stg_deel_it_public__contracts') }}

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

billing_dates as (

    select
        contract_addons.id as contract_addon_id,
        coalesce(contract_addons.active_on, contracts.created_date) as billing_start_date,
        dateadd(
            'month',
            contract_addons.duration,
            coalesce(contract_addons.active_on, contracts.created_date)
        ) as billing_end_date
    from contract_addons
        left join rental_contracts
            on contract_addons.rental_contract_id = rental_contracts.id
        left join purchase_contracts
            on contract_addons.purchase_contract_id = purchase_contracts.id
        left join contracts
            on contracts.id = coalesce(
                rental_contracts.contract_id,
                purchase_contracts.contract_id
            )

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

initial_rental_terms as (

    select
        contract_id,
        initial_rental_term
    from {{ ref('int_deel_it_rental_contracts_initial_term') }}

),

/*
Here we embed some business logic because we lost the connection
between contract addons and their initial configuration, see:
https://letsdeel.slack.com/archives/C07GH8S6NHH/p1723801198863599

So we say:
1. If the addon was for the rental contract, then
contracts.rental_term will hold the original value for duration
2. If it's a purchase contract then it cannot be changed so
the current duration must be the initial duration

*/
addon_initial_durations as (

    select
        contract_addons.id as contract_addon_id,
        case
            when contract_addons.rental_contract_id is not null
                then initial_rental_terms.initial_rental_term
            else contract_addons.duration
        end as initial_duration
    from contract_addons
        left join rental_contracts
            on contract_addons.rental_contract_id = rental_contracts.id
        left join initial_rental_terms
            on rental_contracts.contract_id = initial_rental_terms.contract_id

),

final as (

    select
        contract_addons.id,
        contracts.id as contract_id,
        rental_contracts.id as rental_contract_id,
        purchase_contracts.id as purchase_contract_id,
        management_contracts.id as management_contract_id,
        coalesce(
            rental_contracts.status,
            purchase_contracts.status,
            management_contracts.status
        ) as status,
        coalesce(
            rental_contracts.pending_on,
            purchase_contracts.pending_on,
            management_contracts.pending_on
        ) as ordered_on,
        organizations.id as organization_id,
        organizations.organization_name,
        contract_addons.addon_type,
        contract_addons.addon_id,
        addon_meta.name as addon_name,
        contract_addons.is_premium,
        contracts.created_date,
        contract_addons.active_on,
        billing_dates.billing_start_date,
        billing_dates.billing_end_date,
        contract_addons.price_currency,
        contract_addons.price_amount as monthly_price_amount,
        contract_addons.duration,
        (
            contract_addons.price_amount
            * contract_addons.duration
        ) as total_contract_current_value_amount,
        contract_addons.price_currency as total_contract_current_value_currency,
        addon_initial_durations.initial_duration,
        (
            contract_addons.price_amount
            * addon_initial_durations.initial_duration
        ) as total_contract_initial_value_amount,
        contract_addons.price_currency as total_contract_initial_value_currency,
        (
            contract_addons.price_amount
            * contract_addons.duration
            * fx_rates_to_gbp.rate
        ) as total_contract_current_value_gbp,
        (
            contract_addons.price_amount
            * addon_initial_durations.initial_duration
            * fx_rates_to_gbp.rate
        ) as total_contract_initial_value_gbp,
        (
            contract_addons.price_amount
            * contract_addons.duration
            * fx_rates_to_usd.rate
        ) as total_contract_current_value_usd,
        (
            contract_addons.price_amount
            * addon_initial_durations.initial_duration
            * fx_rates_to_usd.rate
        ) as total_contract_initial_value_usd,
        contract_addons.payment_schema,
        coalesce(addon_discounts.discount_percent, 0) as payment_schema_discount,
        greatest(
            0,
            contract_addons.discount - coalesce(addon_discounts.discount_percent, 0)
        ) as custom_discount,
        contract_addons.discount as total_discount,
        round(
            (
                contract_addons.price_amount
                / (
                    1 - greatest(
                        0,
                        contract_addons.discount - coalesce(addon_discounts.discount_percent, 0)
                    )
                )
            ) * addon_initial_durations.initial_duration,
            2
        ) as list_price,
        round(
            (
                contract_addons.price_amount * addon_initial_durations.initial_duration
            )
            - (
                (
                    contract_addons.price_amount
                    / (
                        1 - greatest(
                            0,
                            contract_addons.discount - coalesce(addon_discounts.discount_percent, 0)
                        )
                    )
                ) * addon_initial_durations.initial_duration
            ),
            2
        ) as custom_discount_value_amount,
        countries.country_code,
        countries.country_name,
        countries.region,
        countries.is_core,
        billing_entities.id as billing_entity_id,
        billing_entities.billing_entity_name,
        hofy_subsidiaries.id as hofy_subsidiary_id,
        hofy_subsidiaries.hofy_subsidiary_name,
        row_number() over (
            partition by
                purchase_contract_id,
                rental_contract_id,
                management_contract_id,
                contract_addons.addon_type
            order by contract_addons.active_on desc
        ) = 1 as is_latest_addon_type_entry,
        (
            addon_meta.addon_type = 'service'
            and addon_meta.target = 'asset'
            and addon_meta.is_premium
            and not addon_meta.is_public
        ) as is_device_lifecycle_management,
        (
            case
                when
                    contract_addons.rental_contract_id is not null
                    and contract_addons.management_contract_id is null
                    then 'rental'
                when
                    contract_addons.rental_contract_id is not null
                    and contract_addons.management_contract_id is not null
                    then 'rental and management'
                when
                    contract_addons.purchase_contract_id is not null
                    and contract_addons.management_contract_id is null
                    then 'purchase'
                when
                    contract_addons.purchase_contract_id is not null
                    and contract_addons.management_contract_id is not null
                    then 'purchase and managment'
                when
                    contract_addons.management_contract_id is not null
                    and contract_addons.rental_contract_id is null
                    and contract_addons.purchase_contract_id is null
                    then 'managment'
            end
        ) as sub_contract_type
    from contract_addons
        left join addon_meta
            on contract_addons.addon_id = addon_meta.id
        left join rental_contracts
            on contract_addons.rental_contract_id = rental_contracts.id
        left join purchase_contracts
            on contract_addons.purchase_contract_id = purchase_contracts.id
        left join management_contracts
            on contract_addons.management_contract_id = management_contracts.id
        left join contracts
            on coalesce(
                rental_contracts.contract_id,
                purchase_contracts.contract_id,
                management_contracts.contract_id
            ) = contracts.id
        left join addon_initial_durations
            on contract_addons.id = addon_initial_durations.contract_addon_id
        left join fx_rates as fx_rates_to_gbp
            on
                contract_addons.price_currency = fx_rates_to_gbp.from_currency
                and contracts.created_date = fx_rates_to_gbp.apply_on
                and fx_rates_to_gbp.to_currency = 'GBP'
        left join fx_rates as fx_rates_to_usd
            on
                contract_addons.price_currency = fx_rates_to_usd.from_currency
                and contracts.created_date = fx_rates_to_usd.apply_on
                and fx_rates_to_usd.to_currency = 'USD'
        left join billing_dates
            on contract_addons.id = billing_dates.contract_addon_id
        left join organizations
            on
                coalesce(
                    rental_contracts.organization_id,
                    purchase_contracts.organization_id,
                    management_contracts.organization_id
                ) = organizations.id
        left join addresses
            on coalesce(
                rental_contracts.billing_to_address_id,
                purchase_contracts.billing_to_address_id,
                management_contracts.billing_to_address_id
            ) = addresses.id
        left join countries
            on addresses.country = countries.country_code
        left join billing_entities
            on coalesce(
                rental_contracts.billing_entity_id,
                purchase_contracts.billing_entity_id,
                management_contracts.billing_entity_id
            ) = billing_entities.id
        left join hofy_subsidiaries
            on coalesce(
                rental_contracts.hofy_subsidiary_id,
                purchase_contracts.hofy_subsidiary_id,
                management_contracts.hofy_subsidiary_id
            ) = hofy_subsidiaries.id
        left join addon_discounts
            on
                contract_addons.payment_schema = addon_discounts.payment_schemas
                and contract_addons.duration = addon_discounts.durations -- DEBT: Should be joined on initial duration not current duration
                and contract_addons.addon_id = addon_discounts.addon_id
    where 'cancelled' != coalesce(
        rental_contracts.status,
        purchase_contracts.status,
        management_contracts.status
    )

)

select *
from final
