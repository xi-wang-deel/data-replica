-- int_deel_it_end_of_contract_purchase_costs

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with residual_values as (

    select
        product_brand,
        subscription_length,
        residual_value_pct
    from {{ ref('stg_seeds__deel_it_residual_values') }}

),

item_prices as (

    select
        rental_contract_id,
        item_id,
        variant_id,
        procurement_amount,
        procurement_currency
    from {{ ref('int_deel_it_item_procurement_prices') }}
    where rental_contract_id is not null

),

variants as (

    select
        variants.id as variant_id,
        products.brand as product_brand,
        pch.parent_product_category
    from {{ ref('stg_deel_it_public__variants') }} as variants
        inner join {{ ref('stg_deel_it_public__products') }} as products
            on variants.product_id = products.id
        inner join {{ ref('stg_deel_it_public__product_category_hierarchy') }} as pch
            on products.category = pch.product_category

),

are_devices as (

    select
        product_category,
        is_device
    from {{ ref('stg_deel_it_public__product_category_hierarchy') }}

),

end_of_contract_purchases as (

    select distinct rental_contract_id
    from {{ ref('int_deel_it_invoice_entries') }}
    where invoice_entry_type = 'end_of_contract_purchase'

),

rental_contracts as (

    select
        rental_contracts.id,
        rental_contracts.contract_id,
        rental_contracts.ended_on,
        rental_contracts.initial_rental_term
    from {{ ref('int_deel_it_rental_contracts') }} as rental_contracts
        left join are_devices
            on rental_contracts.product_category = are_devices.product_category
    where
        rental_contracts.status = 'ended'  -- there are three historic contracts where we invoiced for end_of_contract but the status is not set to ended
        and rental_contracts.id in (select end_of_contract_purchases.rental_contract_id from end_of_contract_purchases)
        and rental_contracts.ended_on < current_date()
        and are_devices.is_device -- this filters out most entries, 8890 down to 738 at time of writing

),

fx_rates as (

    select
        apply_on,
        from_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}
    where to_currency = 'USD'

),

final as (

    select
        rental_contracts.id as rental_contract_id,
        rental_contracts.contract_id,
        rental_contracts.ended_on,
        item_prices.procurement_amount,
        item_prices.procurement_currency,
        residual_values.residual_value_pct,
        fx_rates.rate as fx_rate_to_usd,
        case
            when variants.parent_product_category != 'devices' then 0.0
            else
                item_prices.procurement_amount
                * residual_values.residual_value_pct
                * fx_rates.rate
        end as end_of_contract_purchase_cost_usd
    from rental_contracts
        left join item_prices
            on rental_contracts.id = item_prices.rental_contract_id
        left join variants
            on item_prices.variant_id = variants.variant_id
        left join residual_values
            on
                variants.product_brand = residual_values.product_brand
                and rental_contracts.initial_rental_term = residual_values.subscription_length
                and variants.parent_product_category = 'devices'
        left join fx_rates
            on
                rental_contracts.ended_on = fx_rates.apply_on
                and item_prices.procurement_currency = fx_rates.from_currency

)

select * from final
