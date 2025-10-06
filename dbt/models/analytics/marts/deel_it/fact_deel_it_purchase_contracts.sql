-- fact_deel_it_purchase_contracts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}


with raw_purchase_contracts as (

    select
        id,
        contract_id,
        status,
        variant_id,
        product_category,
        price_amount,
        price_currency,
        procurement_amount,
        procurement_currency,
        purchased_on,
        country_multiplier,
        latest_service_addon_duration,
        initial_service_addon_duration,
        unit_price_amount,
        storefront_fee
    from {{ ref('int_deel_it_purchase_contracts') }}

),

raw_variants as (

    select
        id as variant_id,
        sku,
        manufacturer_part_code,
        product_name,
        product_brand,
        product_category,
        parent_product_category,
        os as product_operating_system,
        variant_style,
        product_tier
    from {{ ref('int_deel_it_variants') }}

),

purchase_contracts as (

    select
        raw_purchase_contracts.id,
        raw_purchase_contracts.contract_id,
        raw_purchase_contracts.status,
        raw_purchase_contracts.purchased_on,
        raw_purchase_contracts.variant_id,
        raw_variants.sku,
        raw_variants.manufacturer_part_code,
        raw_variants.product_name,
        raw_variants.product_brand,
        raw_variants.product_category,
        raw_variants.parent_product_category,
        raw_variants.product_operating_system,
        raw_variants.variant_style,
        raw_variants.product_tier,
        raw_purchase_contracts.unit_price_amount,
        raw_purchase_contracts.country_multiplier,
        raw_purchase_contracts.storefront_fee,
        raw_purchase_contracts.price_amount,
        raw_purchase_contracts.price_currency,
        raw_purchase_contracts.procurement_amount,
        raw_purchase_contracts.procurement_currency,
        raw_purchase_contracts.latest_service_addon_duration,
        raw_purchase_contracts.initial_service_addon_duration
    from raw_purchase_contracts
        left join raw_variants
            on raw_purchase_contracts.variant_id = raw_variants.variant_id

),

final as (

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

    from purchase_contracts

)

select * from final
