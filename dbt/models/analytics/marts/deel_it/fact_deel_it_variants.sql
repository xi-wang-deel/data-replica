-- fact_deel_it_variants.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
) }}

with final as (

    select

        -- ids
        id,
        organization_id,
        product_id,

        -- strings
        availability,
        manufacturer_part_code,
        organization_name,
        os,
        product_brand,
        product_category,
        product_name,
        product_tier,
        parent_product_category,
        price_12_months_currency,
        price_24_months_currency,
        price_36_months_currency,
        price_6_months_currency,
        price_purchase_currency,
        tmp_unbundled_price_6_months_amount as unbundled_price_6_months_amount,
        tmp_unbundled_price_6_months_currency as unbundled_price_6_months_currency,
        tmp_unbundled_price_12_months_amount as unbundled_price_12_months_amount,
        tmp_unbundled_price_12_months_currency as unbundled_price_12_months_currency,
        tmp_unbundled_price_24_months_amount as unbundled_price_24_months_amount,
        tmp_unbundled_price_24_months_currency as unbundled_price_24_months_currency,
        tmp_unbundled_price_36_months_amount as unbundled_price_36_months_amount,
        tmp_unbundled_price_36_months_currency as unbundled_price_36_months_currency,
        tmp_unbundled_price_purchase_amount as unbundled_price_purchase_amount,
        tmp_unbundled_price_purchase_currency as unbundled_price_purchase_currency,
        recommended_retail_price_currency,
        sku,
        variant_style,

        -- numerics
        price_12_months_amount,
        price_24_months_amount,
        price_36_months_amount,
        price_6_months_amount,
        price_purchase_amount,
        recommended_retail_price_amount,

        -- booleans
        is_active,
        is_commercial_catalogue,
        is_internal,
        is_refurbished,
        product_is_active,
        was_custom_sourced,

        -- dates
        created_at,
        updated_at,

        -- Semi-structured data
        allowed_acquisition_types,
        allowed_rental_terms

    from {{ ref('int_deel_it_variants') }}

)

select * from final
