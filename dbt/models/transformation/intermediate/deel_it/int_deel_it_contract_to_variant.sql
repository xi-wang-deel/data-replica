-- int_deel_it_contract_to_variant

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
        main_item_id
    from {{ ref('stg_deel_it_public__contracts') }}

),

items as (

    select
        id as item_id,
        variant_id
    from {{ ref('stg_deel_it_public__items') }}

),

rentals as (

    select
        contract_id,
        variant_id
    from {{ ref('stg_deel_it_public__rental_contracts') }}
    where
        status not in ('cancelled', 'ended')
        and is_main
    group by contract_id, variant_id

),

purchases as (

    select
        contract_id,
        variant_id
    from {{ ref('stg_deel_it_public__purchase_contracts') }}

),

final as (

    select
        contracts.id as contract_id,
        coalesce(
            items.variant_id,
            rentals.variant_id,
            purchases.variant_id
        ) as variant_id,
        coalesce(
            rentals.variant_id,
            purchases.variant_id
        ) as contracted_variant_id
    from contracts
        left join items
            on contracts.main_item_id = items.item_id
        left join rentals
            on contracts.id = rentals.contract_id
        left join purchases
            on contracts.id = purchases.contract_id

)

select *
from final
