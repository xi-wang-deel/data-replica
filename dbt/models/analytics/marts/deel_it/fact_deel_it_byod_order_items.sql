-- fact_deel_it_byod_order_items.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}

with final as (

    select

        -- ids
        byod_order_item_id,
        byod_order_id,
        byod_order_public_id,
        order_reference,
        courier_reference,
        variant_id,
        sku,
        warehouse_id,
        organization_id,
        deel_uuid,

        -- strings
        storage_fee_currency,
        unit_purchase_price_currency,
        status,
        tracking_link,
        variant_style,
        os,
        product_name,
        product_brand,
        product_category,
        warehouse_name,
        warehouse_country_code,
        warehouse_country_name,
        warehouse_country_region,
        organization_name,
        organization_type,
        organization_status,

        -- numerics 
        storage_fee_amount,
        unit_purchase_price_amount,
        grace_period_in_months,
        expected_quantity,
        received_quantity,
        outstanding_quantity,

        -- booleans 
        is_warehouse_in_core_country,
        is_main_hofy_warehouse,
        deel_it_ready as is_deel_it_ready,

        -- timestamps
        created_at,
        completed_at,
        updated_at,
        estimated_receive_on,
        partially_received_at,
        with_courier_at,
        deel_last_updated_at

    from {{ ref('int_deel_it_byod_order_items') }}
)

select * from final
