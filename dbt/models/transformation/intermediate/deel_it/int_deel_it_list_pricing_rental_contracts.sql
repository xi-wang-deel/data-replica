-- int_deel_it_list_pricing_rental_contracts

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
        created_at,
        organization_id,
        payment_schema,
        payment_schema_discount,
        custom_discount,
        discount_reason,
        base_price_amount,
        base_price_currency,
        unit_price_amount,
        unit_price_currency,
        resell_price_amount,
        resell_price_currency,
        price_amount,
        price_currency,
        country_multiplier,
        storefront_fee
    from {{ ref('stg_deel_it_public__rental_contracts') }}
    where
        status != 'cancelled'
        and contract_type = 'rental'
        and price_amount is not null
        and price_amount > 0

),

contracts as (

    select
        contracts.id,
        terms.bundle_type
    from {{ ref('stg_deel_it_public__contracts') }} as contracts
        left join {{ ref('stg_deel_it_public__term_and_conditions') }} as terms
            on contracts.term_and_condition_id = terms.id

),

organizations as (

    select
        id,
        partner_organization_id
    from {{ ref('stg_deel_it_public__organizations') }}

),

calc_list_prices as (

    select
        rental_contracts.*,
        round(
            (
                rental_contracts.base_price_amount
                * rental_contracts.country_multiplier
                * coalesce((1 + (rental_contracts.storefront_fee / 100.0)), 1)
            ),
            2
        ) as unit_price_calc,
        round(
            (
                rental_contracts.base_price_amount
                * rental_contracts.country_multiplier
                * coalesce((1 + (rental_contracts.storefront_fee / 100.0)), 1)
                * (
                    (1 - (rental_contracts.payment_schema_discount / 100))
                    * (1 - (rental_contracts.custom_discount / 100))
                )
            ),
            2
        ) as price_calc,
        round(
            (
                rental_contracts.base_price_amount
                * rental_contracts.country_multiplier
                * coalesce((1 + (25.0 / 100.0)), 1)
                * (
                    (1 - (rental_contracts.payment_schema_discount / 100.0))
                    * (1 - (0.0 / 100.0))
                )
            ),
            2
        ) as list_price_unbundled,
        round(
            (
                rental_contracts.base_price_amount
                * rental_contracts.country_multiplier
                * coalesce((1 + (0.0 / 100.0)), 1)
                * (
                    (1 - (rental_contracts.payment_schema_discount / 100.0))
                    * (1 - (0.0 / 100.0))
                )
            ),
            2
        ) as list_price_bundled
    from rental_contracts

),

list_prices as (

    select
        calc_list_prices.*,
        contracts.bundle_type,
        case
            when contracts.bundle_type = 'bundled'
                then calc_list_prices.list_price_bundled
            when contracts.bundle_type = 'unbundled'
                then calc_list_prices.list_price_unbundled
        end as list_price_amount,
        calc_list_prices.price_currency as list_price_currency,
        case
            when contracts.bundle_type = 'bundled'
                then calc_list_prices.price_amount - calc_list_prices.list_price_bundled
            when contracts.bundle_type = 'unbundled'
                then calc_list_prices.price_amount - calc_list_prices.list_price_unbundled
        end as discount_amount,
        calc_list_prices.price_currency as discount_currency
    from calc_list_prices
        left join contracts
            on calc_list_prices.contract_id = contracts.id

),

filters as (

    select
        list_prices.id,
        list_prices.organization_id in (
            'b157266e-9909-4a81-b890-49580129f3e3', -- deel
            'a4bf17da-e4b8-4931-8a44-d871db6bda1b'  --   vgw
        ) as is_custom_org_discount_method,
        organizations.partner_organization_id is not null as is_partner_customer,
        coalesce(
            round(list_prices.price_amount, 1) = round(list_prices.price_calc, 1),
            false
        ) as is_price_calc_matching,
        coalesce(
            abs(coalesce(list_prices.price_amount, 0) - coalesce(list_prices.list_price_amount, 0)) < 0.1,
            false
        ) as is_rounding_error
    from list_prices
        left join organizations
            on list_prices.organization_id = organizations.id

),

final as (

    select
        rental_contracts.id,
        rental_contracts.contract_id,
        rental_contracts.created_at,
        rental_contracts.organization_id,
        list_prices.bundle_type,
        rental_contracts.payment_schema,
        rental_contracts.payment_schema_discount,
        rental_contracts.custom_discount,
        rental_contracts.discount_reason,
        rental_contracts.base_price_amount,
        rental_contracts.base_price_currency,
        rental_contracts.unit_price_amount,
        rental_contracts.unit_price_currency,
        rental_contracts.resell_price_amount,
        rental_contracts.resell_price_currency,
        rental_contracts.price_amount,
        rental_contracts.price_currency,
        rental_contracts.country_multiplier,
        rental_contracts.storefront_fee,
        list_prices.unit_price_calc,
        list_prices.price_calc,
        list_prices.list_price_amount,
        list_prices.list_price_currency,
        list_prices.discount_amount,
        list_prices.discount_currency,
        filters.is_custom_org_discount_method,
        filters.is_partner_customer,
        filters.is_price_calc_matching,
        filters.is_rounding_error
    from rental_contracts
        left join list_prices
            on rental_contracts.id = list_prices.id
        left join filters
            on list_prices.id = filters.id
    where filters.is_price_calc_matching and not filters.is_rounding_error

)

select *
from final
