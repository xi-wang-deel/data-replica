-- int_deel_it_target_procurement_price

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with purchase_items as (

    select
        purchase_contracts.id as purchase_contract_id,
        purchase_contracts.contract_id,
        purchase_contracts.variant_id,
        purchase_contracts.country_multiplier,
        contracts.main_item_id as item_id
    from {{ ref('stg_deel_it_public__contracts') }} as contracts
        inner join {{ ref('stg_deel_it_public__purchase_contracts') }} as purchase_contracts
            on contracts.id = purchase_contracts.contract_id
    where contracts.main_item_id is not null

),

first_assignments as (

    select
        rental_contract_id,
        item_id
    from {{ ref('int_deel_it_first_assigned_items') }}

),

rental_items_raw as (

    select
        rental_contracts.id as rental_contract_id,
        rental_contracts.contract_id,
        rental_contracts.variant_id,
        rental_contracts.country_multiplier,
        first_assignments.item_id,
        row_number() over (partition by rental_contracts.contract_id order by rental_contracts.created_at desc) as rn
    from {{ ref('stg_deel_it_public__rental_contracts') }} as rental_contracts
        inner join first_assignments
            on rental_contracts.id = first_assignments.rental_contract_id
    where
        first_assignments.item_id is not null
        and rental_contracts.is_main = true

),

rental_items as (

    select
        rental_contract_id,
        contract_id,
        variant_id,
        country_multiplier,
        item_id
    from rental_items_raw
    where rn = 1

),

contract_items as (

    select
        contract_id,
        purchase_contract_id,
        null as rental_contract_id,
        variant_id,
        country_multiplier,
        item_id
    from purchase_items
    union all
    select
        contract_id,
        null as purchase_contract_id,
        rental_contract_id,
        variant_id,
        country_multiplier,
        item_id
    from rental_items

),

variants as (

    select
        id,
        tmp_unbundled_price_purchase_amount
    from {{ ref('int_deel_it_variants') }}

),

items as (

    select
        id,
        is_dropship,
        case
            when
                is_dropship = true
                or is_dropship is null
                then 1
            else 0.91 -- pricing model targets a 9% procurement discount (ex-dropship)
        end as target_procurement_pct_of_rrp
    from {{ ref('int_deel_it_items') }}

),

final as (

    select
        contract_items.contract_id,
        contract_items.purchase_contract_id,
        contract_items.rental_contract_id,
        contract_items.variant_id,
        contract_items.country_multiplier,
        contract_items.item_id,
        items.is_dropship,
        items.target_procurement_pct_of_rrp,
        variants.tmp_unbundled_price_purchase_amount as us_rrp,
        round(
            variants.tmp_unbundled_price_purchase_amount
            * contract_items.country_multiplier
            * items.target_procurement_pct_of_rrp,
            2
        ) as target_usd_procurement_price
    from contract_items
        left join variants
            on contract_items.variant_id = variants.id
        left join items
            on contract_items.item_id = items.id

)

select *
from final
