-- fact_deel_it_purchase_contracts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        contract_id,
        id,
        variant_id,

        -- strings
        manufacturer_part_code,
        parent_product_category,
        price_currency,
        procurement_currency,
        product_brand,
        product_category,
        product_name,
        product_operating_system,
        product_tier,
        sku,
        status,
        variant_style,

        -- numerics
        country_multiplier,
        initial_service_addon_duration,
        latest_service_addon_duration,
        price_amount,
        procurement_amount,
        storefront_fee,
        unit_price_amount,

        -- booleans

        -- dates
        purchased_on

    from {{ ref('stg_hofy_s3__purchase_contracts') }}

)

select * from final
