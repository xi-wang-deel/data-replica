-- fact_deel_it_order_items.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        assignment_id,
        contract_id,
        delivery_address_id,
        id,
        item_id,
        order_id,
        organization_id,
        service_bundle_id,
        user_id,
        variant_id,
        warehouse_id,
        warranty_bundle_id,

        -- strings
        budget_currency,
        order_item_status,
        order_status,
        organization_name,
        parent_product_category,
        payment_schema,
        product_brand,
        product_category,
        product_name,
        sku,
        to_country_code,
        to_country_name,
        to_country_region,
        warehouse_country_name,
        warehouse_country_region,
        warehouse_name,

        -- numerics
        budget_amount,
        budget_amount_gbp,
        custom_sourcing_fee_gbp,
        organization_approved_order_sequence,
        organization_user_first_order_sequence,
        tcv_gbp,
        user_approved_order_sequence,

        -- booleans
        express_delivery_requested,
        is_approved,
        is_main_hofy_warehouse,
        is_warehouse_in_core_country,
        to_country_is_core,
        was_custom_sourced,

        -- dates
        created_at,
        decision_at,
        delivered_on,
        with_courier_on

    from {{ ref('stg_hofy_s3__order_items') }}

)

select * from final
