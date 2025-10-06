-- int_deel_it_purchase_orders

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_purchase_orders as (

    select
        id,
        purchase_order_reference,
        purchase_order_supplier_reference,
        supplier_id,
        status,
        created_at,
        ordered_on,
        pending_receipt_on,
        pending_billing_at,
        approved_at,
        estimated_receive_on,
        handling_cost_amount,
        handling_cost_currency,
        total_net_price_amount,
        total_net_price_currency,
        to_warehouse_id,
        hofy_subsidiary_id,
        is_dropship
    from {{ ref('stg_deel_it_public__purchase_orders') }}

),

suppliers as (

    select
        id,
        supplier_name,
        supplier_billing_country_code,
        supplier_billing_country_name
    from {{ ref('int_deel_it_suppliers') }}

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

shipments as (

    select
        id,
        purchase_order_id,
        shipment_type,
        from_type,
        to_type,
        booked_on,
        with_courier_on,
        completed_on,
        row_number() over (
            partition by purchase_order_id
            order by completed_on desc
        ) as idx_purchase_order_desc
    from {{ ref('int_deel_it_shipments') }}
    where is_purchase_order_shipment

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
        raw_purchase_orders.supplier_id,
        sum(
            raw_purchase_orders.total_net_price_amount
            * fx_rates.fx_rate
        ) as total_net_price_gbp
    from raw_purchase_orders
        inner join fx_rates
            on
                raw_purchase_orders.ordered_on = fx_rates.apply_on
                and raw_purchase_orders.total_net_price_currency = fx_rates.from_currency
                and fx_rates.to_currency = 'GBP'
    group by raw_purchase_orders.supplier_id
    order by total_net_price_gbp desc
    limit 20

),

final as (

    select
        raw_purchase_orders.id,
        raw_purchase_orders.purchase_order_reference,
        raw_purchase_orders.purchase_order_supplier_reference,
        raw_purchase_orders.supplier_id,
        suppliers.supplier_name,
        case
            when raw_purchase_orders.supplier_id in (select top_20_suppliers.supplier_id from top_20_suppliers)
                then suppliers.supplier_name
            else 'other'
        end as supplier_name_top_20,
        suppliers.supplier_billing_country_code,
        suppliers.supplier_billing_country_name,
        raw_purchase_orders.status,
        raw_purchase_orders.created_at,
        raw_purchase_orders.ordered_on,
        raw_purchase_orders.pending_receipt_on,
        raw_purchase_orders.pending_billing_at,
        raw_purchase_orders.approved_at,
        raw_purchase_orders.estimated_receive_on,
        raw_purchase_orders.handling_cost_amount,
        raw_purchase_orders.handling_cost_currency,
        (
            raw_purchase_orders.handling_cost_amount
            * fx_handling_gbp.fx_rate
        ) as handling_cost_amount_gbp,
        (
            raw_purchase_orders.handling_cost_amount
            * fx_handling_usd.fx_rate
        ) as handling_cost_amount_usd,
        raw_purchase_orders.total_net_price_amount,
        raw_purchase_orders.total_net_price_currency,
        (
            raw_purchase_orders.total_net_price_amount
            * fx_net_price_gbp.fx_rate
        ) as total_net_price_amount_gbp,
        (
            raw_purchase_orders.total_net_price_amount
            * fx_net_price_usd.fx_rate
        ) as total_net_price_amount_usd,
        raw_purchase_orders.to_warehouse_id,
        warehouses.warehouse_name,
        warehouses.warehouse_country_code,
        warehouses.warehouse_country_name,
        warehouses.warehouse_country_region,
        warehouses.is_warehouse_in_core_country,
        warehouses.is_main_hofy_warehouse,
        raw_purchase_orders.hofy_subsidiary_id,
        hofy_subsidiaries.hofy_subsidiary_name,
        raw_purchase_orders.is_dropship,
        shipments.shipment_type,
        shipments.from_type as shipment_from_type,
        shipments.to_type as shipment_to_type,
        shipments.booked_on as shipment_booked_on,
        shipments.with_courier_on as shipment_with_courier_on,
        shipments.completed_on as shipment_completed_on,
        datediff(
            'DAY',
            raw_purchase_orders.ordered_on,
            raw_purchase_orders.approved_at
        ) as processing_time,
        datediff(
            'DAY',
            raw_purchase_orders.approved_at,
            raw_purchase_orders.pending_billing_at
        ) as delivery_time
    from raw_purchase_orders
        left join suppliers
            on raw_purchase_orders.supplier_id = suppliers.id
        left join warehouses
            on raw_purchase_orders.to_warehouse_id = warehouses.warehouse_id
        left join hofy_subsidiaries
            on raw_purchase_orders.hofy_subsidiary_id = hofy_subsidiaries.id
        left join shipments
            on
                raw_purchase_orders.id = shipments.purchase_order_id
                and shipments.idx_purchase_order_desc = 1
        left join fx_rates as fx_handling_gbp
            on
                raw_purchase_orders.ordered_on = fx_handling_gbp.apply_on
                and raw_purchase_orders.handling_cost_currency = fx_handling_gbp.from_currency
                and fx_handling_gbp.to_currency = 'GBP'
        left join fx_rates as fx_handling_usd
            on
                raw_purchase_orders.ordered_on = fx_handling_usd.apply_on
                and raw_purchase_orders.handling_cost_currency = fx_handling_usd.from_currency
                and fx_handling_usd.to_currency = 'USD'
        left join fx_rates as fx_net_price_gbp
            on
                raw_purchase_orders.ordered_on = fx_net_price_gbp.apply_on
                and raw_purchase_orders.total_net_price_currency = fx_net_price_gbp.from_currency
                and fx_net_price_gbp.to_currency = 'GBP'
        left join fx_rates as fx_net_price_usd
            on
                raw_purchase_orders.ordered_on = fx_net_price_usd.apply_on
                and raw_purchase_orders.total_net_price_currency = fx_net_price_usd.from_currency
                and fx_net_price_usd.to_currency = 'USD'

)

select *
from final
