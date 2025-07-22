-- int_deel_it_item_procurement_tax

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with purchase_orders as (

    select
        id as purchase_order_id,
        status,
        supplier_id,
        ordered_on,
        is_dropship,
        total_tax_amount,
        total_tax_currency,
        total_price_amount,
        total_price_currency,
        total_net_price_amount,
        total_net_price_currency,
        handling_cost_amount,
        handling_cost_currency
    from {{ ref('stg_deel_it_public__purchase_orders') }}

),

purchase_order_items as (

    select
        id as purchase_order_item_id,
        purchase_order_id,
        quantity,
        billed_quantity,
        received_quantity,
        price_amount,
        price_currency,
        unit_price_amount,
        unit_price_currency
    from {{ ref('stg_deel_it_public__purchase_order_items') }}

),

items as (

    select
        id as item_id,
        created_at,
        valuation_initial_cost_currency,
        valuation_initial_cost_exchange_rate,
        purchase_order_item_id
    from {{ ref('stg_deel_it_public__items') }}

),

suppliers as (

    select
        id as supplier_id,
        billing_address_id
    from {{ ref('stg_deel_it_public__suppliers') }}

),

addresses as (

    select
        id as address_id,
        country_code
    from {{ ref('int_deel_it_addresses') }}

),

tax_per_po_item as (

    select
        purchase_orders.purchase_order_id,
        purchase_orders.status as purchase_order_status,
        purchase_order_items.purchase_order_item_id,
        purchase_orders.ordered_on,
        purchase_orders.supplier_id,
        purchase_order_items.price_amount,
        purchase_order_items.price_currency,
        purchase_order_items.unit_price_amount,
        purchase_order_items.unit_price_currency,
        purchase_order_items.quantity,
        purchase_orders.total_net_price_amount,
        purchase_orders.total_net_price_currency,
        purchase_orders.total_tax_amount,
        purchase_orders.total_tax_currency,
        case
            when purchase_orders.status = 'draft' then null
            else (
                purchase_orders.total_tax_amount
                * (
                    purchase_order_items.unit_price_amount
                    / purchase_orders.total_net_price_amount
                )
            )
        end as pro_rata_item_tax_amount
    from purchase_order_items
        inner join purchase_orders
            on
                purchase_order_items.purchase_order_id = purchase_orders.purchase_order_id
                and purchase_order_items.price_currency = purchase_orders.total_price_currency

),

final as (

    select
        items.item_id,
        items.created_at as item_created_at,
        tax_per_po_item.ordered_on as item_ordered_on,
        tax_per_po_item.purchase_order_id,
        tax_per_po_item.purchase_order_item_id,
        tax_per_po_item.supplier_id,
        addresses.country_code,
        tax_per_po_item.price_amount,
        tax_per_po_item.price_currency,
        tax_per_po_item.unit_price_amount,
        tax_per_po_item.unit_price_currency,
        tax_per_po_item.quantity,
        tax_per_po_item.total_net_price_amount,
        tax_per_po_item.total_net_price_currency,
        tax_per_po_item.total_tax_amount,
        tax_per_po_item.total_tax_currency,
        tax_per_po_item.pro_rata_item_tax_amount,
        items.valuation_initial_cost_exchange_rate,
        coalesce(
            items.valuation_initial_cost_currency,
            tax_per_po_item.price_currency
        ) as item_procurement_tax_currency,
        case
            when addresses.country_code in ('GB', 'NL')
                then 0
            else round(tax_per_po_item.pro_rata_item_tax_amount * items.valuation_initial_cost_exchange_rate, 2)
        end as item_procurement_tax_amount
    from items
        left join tax_per_po_item
            on items.purchase_order_item_id = tax_per_po_item.purchase_order_item_id
        left join suppliers
            on tax_per_po_item.supplier_id = suppliers.supplier_id
        left join addresses
            on suppliers.billing_address_id = addresses.address_id

)

select *
from final
