-- int_deel_it_clearance_costs

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with end_of_rental_collection as (

    select
        product_category,
        collection_cost_usd
    from {{ ref('stg_seeds__deel_it_end_of_rental_collection') }}

),

recovery_rate_non_devices as (

    select
        product_category,
        recovery_rate
    from {{ ref('stg_seeds__deel_it_recovery_rate_non_devices') }}

),

recovery_rate_devices as (

    select
        rental_length_months,
        recovery_rate
    from {{ ref('stg_seeds__deel_it_recovery_rate_devices') }}

),

contract_rental_terms as (

    select
        id as contract_id,
        initial_rental_term
    from {{ ref('int_deel_it_contracts') }}

),

rental_contracts as (

    select
        rental_contracts.id as rental_contract_id,
        rental_contracts.contract_id,
        rental_contracts.variant_id,
        rental_contracts.created_at,
        contract_rental_terms.initial_rental_term,
        rental_contracts.country_multiplier,
        rental_contracts.contract_type
    from {{ ref('stg_deel_it_public__rental_contracts') }} as rental_contracts
        inner join contract_rental_terms
            on rental_contracts.contract_id = contract_rental_terms.contract_id
    where rental_contracts.status != 'cancelled'

),

variants as (

    select
        variants.id as variant_id,
        products.brand,
        products.category as product_category,
        pch.parent_product_category
    from {{ ref('stg_deel_it_public__variants') }} as variants
        inner join {{ ref('stg_deel_it_public__products') }} as products
            on variants.product_id = products.id
        inner join {{ ref('stg_deel_it_public__product_category_hierarchy') }} as pch
            on products.category = pch.product_category

),

final as (

    select
        rental_contracts.rental_contract_id,
        (
            (end_of_rental_collection.collection_cost_usd + 32.76)  -- 32.76 is fixed value from https://hofy-workspace.slack.com/archives/C062LRH6JDB/p1699549108136919?thread_ts=1699547980.160679&cid=C062LRH6JDB
            * case
                when variants.parent_product_category = 'devices'
                    then recovery_rate_devices.recovery_rate
                else
                    recovery_rate_non_devices.recovery_rate
            end  -- Recovery rate is computed differently for devices
        ) as clearance_cost_usd
    from rental_contracts
        inner join variants
            on rental_contracts.variant_id = variants.variant_id
        left join end_of_rental_collection
            on variants.product_category = end_of_rental_collection.product_category
        left join recovery_rate_non_devices
            on variants.product_category = recovery_rate_non_devices.product_category
        left join recovery_rate_devices
            on rental_contracts.initial_rental_term = recovery_rate_devices.rental_length_months

)

select * from final
