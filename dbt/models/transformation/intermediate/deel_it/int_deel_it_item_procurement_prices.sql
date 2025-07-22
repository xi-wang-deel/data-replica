-- int_deel_it_item_procurement_prices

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
        purchase_contracts.pending_on as order_date,
        purchase_contracts.variant_id,
        purchase_contracts.price_currency,
        purchase_contracts.country_multiplier,
        contracts.main_item_id as item_id
    from {{ ref('stg_deel_it_public__contracts') }} as contracts
        inner join {{ ref('stg_deel_it_public__purchase_contracts') }} as purchase_contracts
            on purchase_contracts.contract_id = contracts.id
    where contracts.main_item_id is not null

),

first_assignments as (

    select
        rental_contract_id,
        item_id
    from {{ ref('int_deel_it_first_assigned_items') }}

),

rental_items as (

    select
        rental_contracts.id as rental_contract_id,
        rental_contracts.created_at as order_date,
        rental_contracts.variant_id,
        rental_contracts.price_currency,
        rental_contracts.country_multiplier,
        first_assignments.item_id
    from {{ ref('stg_deel_it_public__rental_contracts') }} as rental_contracts
        inner join first_assignments
            on rental_contracts.id = first_assignments.rental_contract_id
    where first_assignments.item_id is not null

),

contract_items as (

    select
        null as rental_contract_id,
        purchase_contract_id,
        order_date,
        variant_id,
        price_currency,
        country_multiplier,
        item_id
    from purchase_items
    union all
    select
        rental_contract_id,
        null as purchase_contract_id,
        order_date,
        variant_id,
        price_currency,
        country_multiplier,
        item_id
    from rental_items

),

item_initial_costs as (

    select
        id as item_id,
        purchase_order_item_id,
        variant_id,
        received_on,
        valuation_initial_cost_amount,
        valuation_initial_cost_currency,
        (
            case
                when
                    valuation_initial_cost_amount is not null
                    and valuation_initial_cost_amount != 0.0
                    then valuation_initial_cost_amount
            end
        ) as procurement_amount,
        (
            case
                when
                    valuation_initial_cost_amount is not null
                    and valuation_initial_cost_amount != 0.0
                    then valuation_initial_cost_currency
            end
        ) as procurement_currency
    from {{ ref('stg_deel_it_public__items') }}

),

purchase_order_items as (

    select
        id as purchase_order_item_id,
        unit_price_amount,
        unit_price_currency
    from {{ ref('stg_deel_it_public__purchase_order_items') }}

),

items_procurement_tax as (

    select
        item_id,
        item_procurement_tax_amount,
        item_procurement_tax_currency
    from {{ ref('int_deel_it_item_procurement_tax') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['contract_items.rental_contract_id', 
        'contract_items.purchase_contract_id', 'contract_items.item_id']) }} as unique_key,
        contract_items.rental_contract_id,
        contract_items.purchase_contract_id,
        contract_items.country_multiplier,
        contract_items.variant_id,
        contract_items.item_id,
        item_initial_costs.procurement_amount as items_table_procurement_amount,
        purchase_order_items.unit_price_amount as po_table_procurement_amount,
        items_procurement_tax.item_procurement_tax_amount,
        (
            coalesce(
                item_initial_costs.procurement_amount,
                purchase_order_items.unit_price_amount
            )
            + coalesce(
                items_procurement_tax.item_procurement_tax_amount,
                0
            )
        ) as procurement_amount,
        coalesce(
            item_initial_costs.procurement_currency,
            purchase_order_items.unit_price_currency
        ) as procurement_currency
    from contract_items
        left join item_initial_costs
            on contract_items.item_id = item_initial_costs.item_id
        left join purchase_order_items
            on item_initial_costs.purchase_order_item_id = purchase_order_items.purchase_order_item_id
        left join items_procurement_tax
            on contract_items.item_id = items_procurement_tax.item_id

)

select *
from final
