-- int_deel_it_list_pricing_purchase_contracts

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_purchase_contracts as (

    select
        id,
        contract_id,
        created_at,
        organization_id,
        unit_price_amount,
        unit_price_currency,
        price_amount,
        price_currency,
        country_multiplier,
        storefront_fee
    from {{ ref('stg_deel_it_public__purchase_contracts') }}
    where
        status != 'cancelled'
        and price_amount is not null
        and price_amount > 0

),

calc_list_prices as (

    select
        raw_purchase_contracts.*,
        round(
            (
                raw_purchase_contracts.unit_price_amount
                * raw_purchase_contracts.country_multiplier
                * coalesce((1 + (raw_purchase_contracts.storefront_fee / 100.0)), 1)
            ),
            2
        ) as price_calc,
        round(
            (
                raw_purchase_contracts.unit_price_amount
                * raw_purchase_contracts.country_multiplier
                * coalesce((1 + (25.0 / 100.0)), 1)
            ),
            2
        ) as list_price_amount
    from raw_purchase_contracts

),

final as (

    select
        calc_list_prices.*,
        calc_list_prices.price_currency as list_price_currency,
        calc_list_prices.price_amount - calc_list_prices.list_price_amount as discount_amount,
        calc_list_prices.price_currency as discount_currency,
        coalesce(
            round(calc_list_prices.price_amount, 1) = round(calc_list_prices.price_calc, 1),
            false
        ) as is_price_calc_matching,
        coalesce(
            abs(coalesce(calc_list_prices.price_amount, 0) - coalesce(calc_list_prices.list_price_amount, 0)) < 0.1,
            false
        ) as is_rounding_error
    from calc_list_prices
    where is_price_calc_matching and not is_rounding_error

)

select *
from final
