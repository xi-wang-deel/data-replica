-- fact_deel_it_purchase_order_items.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with final as (

    select

        -- ids
        hofy_subsidiary_id,
        id,
        purchase_order_id,
        supplier_id,
        variant_id,
        warehouse_id,

        -- strings
        hofy_subsidiary_name,
        parent_product_category,
        product_brand,
        product_category,
        product_name,
        purchase_order_currency,
        purchase_order_reference,
        sku,
        status,
        supplier_billing_country_code,
        supplier_billing_country_name,
        supplier_name,
        supplier_name_top_20,
        variant_style,
        warehouse_country_code,
        warehouse_country_name,
        warehouse_country_region,
        warehouse_name,
        warranty,
        receipt_status,

        -- numerics
        price_amount,
        price_amount_usd,
        quantity,
        received_quantity,
        unit_price_amount,
        unit_price_usd as unit_price_amount_usd,

        -- booleans
        is_dropship,
        is_main_hofy_warehouse,
        is_warehouse_in_core_country,

        -- dates
        estimated_receive_on,
        ordered_on

    from {{ ref('int_deel_it_purchase_order_items') }}

)

select * from final
