-- int_deel_it_expected_end_of_rental_contract_prices

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with contracts as (

    select
        id,
        created_at,
        created_date,
        term_and_condition_id,
        rollover_price,
        rollover_price_currency
    from {{ ref('stg_deel_it_public__contracts') }}

),

term_and_conditions as (

    select
        id,
        name,
        bundle_type
    from {{ ref('stg_deel_it_public__term_and_conditions') }}

),

rental_contract_dates as (

    select
        rental_contracts.contract_id,
        min(rental_contracts.active_on) as first_active_date,
        date_trunc('month', min(rental_contracts.active_on)) as billing_start_month,
        greatest(
            0,
            datediff(
                'month',
                date_trunc('month', min(rental_contracts.active_on)),
                date_trunc('month', current_date())
            )
        ) as used_months
    from {{ ref('stg_deel_it_public__rental_contracts') }} as rental_contracts
    group by rental_contracts.contract_id

),

raw_rental_contracts as (

    select
        rental_contracts.id,
        rental_contracts.price_currency,
        rental_contracts.payment_schema_discount,
        rental_contracts.custom_discount,
        rental_contracts.variant_id,
        rental_contracts.contract_id,
        rental_contract_dates.first_active_date,
        rental_contract_dates.billing_start_month,
        rental_contract_dates.used_months,
        rental_contracts.cancellation_discount,
        rental_contracts.contract_type
    from {{ ref('stg_deel_it_public__rental_contracts') }} as rental_contracts
        left join rental_contract_dates
            on rental_contracts.contract_id = rental_contract_dates.contract_id

),

variants as (

    select
        id,
        sku,
        variant_style,
        product_name,
        product_brand,
        product_category,
        parent_product_category
    from {{ ref('int_deel_it_variants') }}

),

contract_rrp as (

    select
        rental_contract_id,
        us_rrp,
        country_multiplier,
        round(
            us_rrp * country_multiplier,
            2
        ) as local_rrp_in_usd
    from {{ ref('int_deel_it_target_procurement_price') }}

),

end_of_contract_purchase_costs as (

    select
        product_brand,
        used_months,
        purchase_cost_as_pct_of_rrp
    from {{ ref('stg_seeds__deel_it_end_of_contract_purchase_costs_as_pct_of_rrp') }}

),

latest_store_fx_date as (

    select
        from_currency,
        to_currency,
        max(apply_on) as latest_fx_date
    from {{ ref('stg_deel_it_public__exchange_rates') }}
    where rate_type = 'store'
    group by from_currency, to_currency

),

fx_rates as (

    select
        fx.apply_on,
        fx.from_currency,
        fx.to_currency,
        fx.rate
    from {{ ref('stg_deel_it_public__exchange_rates') }} as fx
        left join latest_store_fx_date
            on
                fx.from_currency = latest_store_fx_date.from_currency
                and fx.to_currency = latest_store_fx_date.to_currency
    where
        fx.rate_type = 'store'
        and latest_store_fx_date.latest_fx_date = fx.apply_on

),

uninvoiced_amount as (

    select
        rental_contract_id,
        sum(revenue) as uninvoiced_amount
    from {{ ref('int_deel_it_invoice_entries') }}
    -- end figure might change a bit, but it is now more accurate since we account for defers across time period. Keep for now.
    where
        rental_contract_id is not null
        and invoice_entry_type = 'rental'
        and is_invoiced = false
    group by rental_contract_id
    -- set to rental only for now to match in-platform calculations,
    -- Product team has postponed expanding this to include uninvoiced service addons for now

),

final as (

    select
        raw_rental_contracts.id as rental_contract_id,
        raw_rental_contracts.contract_id,
        term_and_conditions.bundle_type,
        contracts.term_and_condition_id,
        contracts.rollover_price,
        raw_rental_contracts.custom_discount / 100 as custom_discount,
        raw_rental_contracts.payment_schema_discount / 100 as payment_schema_discount,
        variants.product_brand,
        variants.parent_product_category,
        contract_rrp.local_rrp_in_usd,
        raw_rental_contracts.used_months,
        end_of_contract_purchase_costs.purchase_cost_as_pct_of_rrp,
        raw_rental_contracts.price_currency,
        coalesce(fx_rates_from_usd.rate, 1) as fx_rate_from_usd,
        round(
            case
                when variants.parent_product_category = 'devices'
                    then case
                        when term_and_conditions.bundle_type = 'bundled'
                            then (
                                case
                                    when term_and_conditions.name = 'v1'
                                        then 6
                                    else 9
                                end
                            ) * contracts.rollover_price
                            * (1 - coalesce(raw_rental_contracts.custom_discount, 0) / 100)
                            * (1 - coalesce(raw_rental_contracts.payment_schema_discount, 0) / 100)
                        else
                            contract_rrp.local_rrp_in_usd
                            * end_of_contract_purchase_costs.purchase_cost_as_pct_of_rrp
                            * coalesce(fx_rates_from_usd.rate, 1)
                    end
                else 1
            end,
            2
        ) as expected_end_of_contract_purchase_price,
        uninvoiced_amount.uninvoiced_amount,
        raw_rental_contracts.cancellation_discount,
        case
            when raw_rental_contracts.contract_type = 'rolling'
                then 0
            else round(
                uninvoiced_amount.uninvoiced_amount
                * (1 - raw_rental_contracts.cancellation_discount),
                2
            )
        end as expected_early_cancellation_fee
    from raw_rental_contracts
        left join contracts
            on raw_rental_contracts.contract_id = contracts.id
        left join term_and_conditions
            on contracts.term_and_condition_id = term_and_conditions.id
        left join variants
            on raw_rental_contracts.variant_id = variants.id
        left join contract_rrp
            on raw_rental_contracts.id = contract_rrp.rental_contract_id
        left join end_of_contract_purchase_costs
            on
                variants.product_brand = end_of_contract_purchase_costs.product_brand
                and raw_rental_contracts.used_months = end_of_contract_purchase_costs.used_months
        left join fx_rates as fx_rates_from_usd
            on
                raw_rental_contracts.price_currency = fx_rates_from_usd.to_currency
                and fx_rates_from_usd.from_currency = 'USD'
        left join uninvoiced_amount
            on raw_rental_contracts.id = uninvoiced_amount.rental_contract_id

)

select *
from final
