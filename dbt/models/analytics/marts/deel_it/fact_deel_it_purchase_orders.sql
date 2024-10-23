-- fact_deel_it_purchase_orders.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        hofy_subsidiary_id,
        id,
        supplier_id,
        to_warehouse_id,

        -- strings
        handling_cost_currency,
        hofy_subsidiary_name,
        purchase_order_reference,
        shipment_from_type,
        shipment_to_type,
        shipment_type,
        status,
        supplier_billing_country_code,
        supplier_billing_country_name,
        supplier_name,
        supplier_name_top_20,
        total_net_price_currency,
        warehouse_country_code,
        warehouse_country_name,
        warehouse_country_region,
        warehouse_name,

        -- numerics
        handling_cost_amount,
        handling_cost_amount_gbp,
        handling_cost_amount_usd,
        processing_time,
        total_net_price_amount,
        total_net_price_amount_gbp,
        total_net_price_amount_usd,

        -- booleans
        has_at_least_one_device,
        is_dropship,
        is_main_hofy_warehouse,
        is_warehouse_in_core_country,

        -- dates
        approved_at,
        created_at,
        declined_at,
        delivery_time,
        estimated_receive_on,
        ordered_on,
        pending_receipt_on,
        shipment_booked_on,
        shipment_completed_on,
        shipment_with_courier_on

    from {{ ref('stg_hofy_s3__purchase_orders') }}

)

select * from final
