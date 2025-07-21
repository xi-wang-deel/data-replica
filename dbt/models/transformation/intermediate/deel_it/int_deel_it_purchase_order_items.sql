-- int_deel_it_purchase_order_items

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_purchase_order_items as (

    select
        id,
        variant_id,
        purchase_order_id,
        unit_price_amount,
        quantity,
        billed_quantity,
        received_quantity,
        receipt_status,
        price_amount,
        price_currency as purchase_order_currency,
        warranty
    from {{ ref('stg_deel_it_public__purchase_order_items') }}

),

purchase_orders as (

    select
        id,
        purchase_order_reference,
        supplier_id,
        status,
        ordered_on,
        estimated_receive_on,
        total_net_price_amount,
        total_net_price_currency,
        to_warehouse_id,
        hofy_subsidiary_id,
        is_dropship
    from {{ ref('stg_deel_it_public__purchase_orders') }}

),

warehouses as (

    select
        warehouse_id,
        warehouse_name,
        warehouse_country_code,
        warehouse_country_name,
        warehouse_country_region,
        is_warehouse_in_core_country,
        is_main_hofy_warehouse
    from {{ ref('int_deel_it_warehouses') }}

),

hofy_subsidiaries as (

    select
        id,
        hofy_subsidiary_name
    from {{ ref('int_deel_it_subsidiaries') }}

),

suppliers as (

    select
        id,
        supplier_name,
        supplier_billing_country_code,
        supplier_billing_country_name
    from {{ ref('int_deel_it_suppliers') }}

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate as fx_rate
    from {{ ref('int_deel_it_fx_spine') }}

),

top_20_suppliers as (

    select
        purchase_orders.supplier_id,
        sum(
            purchase_orders.total_net_price_amount
            * fx_rates.fx_rate
        ) as total_net_price_gbp
    from purchase_orders
        inner join fx_rates
            on
                purchase_orders.ordered_on = fx_rates.apply_on
                and purchase_orders.total_net_price_currency = fx_rates.from_currency
                and fx_rates.to_currency = 'GBP'
    group by purchase_orders.supplier_id
    order by total_net_price_gbp desc
    limit 20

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

final as (

    select
        raw_purchase_order_items.id,
        raw_purchase_order_items.purchase_order_id,
        purchase_orders.purchase_order_reference,
        purchase_orders.status,
        purchase_orders.ordered_on,
        purchase_orders.estimated_receive_on,
        raw_purchase_order_items.purchase_order_currency,
        raw_purchase_order_items.unit_price_amount,
        (raw_purchase_order_items.unit_price_amount * fx_rates.fx_rate) as unit_price_usd,
        raw_purchase_order_items.quantity,
        raw_purchase_order_items.received_quantity,
        raw_purchase_order_items.price_amount,
        (raw_purchase_order_items.price_amount * fx_rates.fx_rate) as price_amount_usd,
        raw_purchase_order_items.variant_id,
        raw_purchase_order_items.receipt_status,
        variants.sku,
        variants.variant_style,
        variants.product_name,
        variants.product_brand,
        variants.product_category,
        variants.parent_product_category,
        purchase_orders.supplier_id,
        suppliers.supplier_name,
        suppliers.supplier_billing_country_code,
        suppliers.supplier_billing_country_name,
        case
            when purchase_orders.supplier_id in (select top_20_suppliers.supplier_id from top_20_suppliers)
                then suppliers.supplier_name
            else 'Other'
        end as supplier_name_top_20,
        purchase_orders.is_dropship,
        purchase_orders.to_warehouse_id as warehouse_id,
        warehouses.warehouse_name,
        warehouses.warehouse_country_code,
        warehouses.warehouse_country_name,
        warehouses.warehouse_country_region,
        warehouses.is_warehouse_in_core_country,
        warehouses.is_main_hofy_warehouse,
        purchase_orders.hofy_subsidiary_id,
        hofy_subsidiaries.hofy_subsidiary_name,
        raw_purchase_order_items.warranty
    from raw_purchase_order_items
        left join purchase_orders
            on raw_purchase_order_items.purchase_order_id = purchase_orders.id
        left join warehouses
            on purchase_orders.to_warehouse_id = warehouses.warehouse_id
        left join hofy_subsidiaries
            on purchase_orders.hofy_subsidiary_id = hofy_subsidiaries.id
        left join suppliers
            on purchase_orders.supplier_id = suppliers.id
        left join variants
            on raw_purchase_order_items.variant_id = variants.id
        inner join fx_rates
            on
                purchase_orders.ordered_on = fx_rates.apply_on
                and raw_purchase_order_items.purchase_order_currency = fx_rates.from_currency
                and fx_rates.to_currency = 'EUR'

)

select * from final
