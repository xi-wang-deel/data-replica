-- int_deel_it_contract_to_main_item_supplier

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
    from {{ ref('int_deel_it_contracts') }}

),

purchase_order_items as (

    select
        id as purchase_order_item_id,
        supplier_id,
        supplier_name,
        supplier_name_top_20
    from {{ ref('int_deel_it_purchase_order_items') }}

),

items as (

    select
        id,
        purchase_order_item_id
    from {{ ref('int_deel_it_items') }}

),

contract_to_supplier as (

    select
        contracts.id as contract_id,
        purchase_order_items.supplier_id,
        purchase_order_items.supplier_name,
        purchase_order_items.supplier_name_top_20
    from contracts
        inner join items
            on contracts.main_item_id = items.id
        inner join purchase_order_items
            on items.purchase_order_item_id = purchase_order_items.purchase_order_item_id

)

select * from contract_to_supplier
