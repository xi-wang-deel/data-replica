-- int_deel_it_item_residual_values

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
        products.brand,
        products.category as product_category,
        pch.parent_product_category
    from {{ ref('stg_deel_it_public__variants') }} as variants
        inner join {{ ref('stg_deel_it_public__products') }} as products on variants.product_id = products.id
        inner join {{ ref('stg_deel_it_public__product_category_hierarchy') }} as pch
            on products.category = pch.product_category

),

contract_rental_terms as (

    select
        id as contract_id,
        initial_rental_term
    from {{ ref('int_deel_it_contracts') }}

),

rental_contracts as (

    select
        rental_contracts.id,
        contract_rental_terms.initial_rental_term,
        rental_contracts.country_multiplier
    from {{ ref('stg_deel_it_public__rental_contracts') }} as rental_contracts
        inner join contract_rental_terms
            on rental_contracts.contract_id = contract_rental_terms.contract_id
    where rental_contracts.status != 'cancelled'

),

npv_residuals as (

    select
        {{ dbt_utils.generate_surrogate_key(['rental_contracts.id', 'item_prices.item_id', 'item_prices.variant_id']) }} as unique_key,
        rental_contracts.id as rental_contract_id,
        item_prices.item_id,
        item_prices.variant_id,
        item_prices.procurement_currency as npv_residual_currency,
        variants.parent_product_category,
        item_prices.procurement_amount,
        residual_values.residual_value_pct,
        rental_contracts.country_multiplier,
        rental_contracts.initial_rental_term,
        case
            when variants.parent_product_category != 'devices' then 0.0
            else
                round(
                    item_prices.procurement_amount
                    * residual_values.residual_value_pct,
                    2
                )
        end as expected_residual_value,
        case
            when variants.parent_product_category != 'devices' then 0.0
            else
                round(
                    item_prices.procurement_amount
                    * residual_values.residual_value_pct
                    * pow(
                        (1 - 0.1175),
                        (cast(rental_contracts.initial_rental_term as float) / 12.0)
                    ), -- Inflation adjustment
                    2
                )
        end as npv_residual_value
    from rental_contracts
        inner join item_prices
            on rental_contracts.id = item_prices.rental_contract_id
        inner join variants on item_prices.variant_id = variants.variant_id
        inner join residual_values
            on
                variants.brand = residual_values.product_brand
                and rental_contracts.initial_rental_term = residual_values.subscription_length

),

final as (

    select * from npv_residuals

)

select * from final
