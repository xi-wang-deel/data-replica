-- stg_hofy_s3__variants.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'dim_variants') }}

),

final as (

    select
        "availability" as availability,
        "created_at" as created_at,
        "id" as id,
        "is_active" as is_active,
        "is_commercial_catalogue" as is_commercial_catalogue,
        "is_internal" as is_internal,
        "is_refurbished" as is_refurbished,
        "manufacturer_part_code" as manufacturer_part_code,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "os" as os,
        "parent_product_category" as parent_product_category,
        "price_12_months_amount" as price_12_months_amount,
        "price_12_months_currency" as price_12_months_currency,
        "price_24_months_amount" as price_24_months_amount,
        "price_24_months_currency" as price_24_months_currency,
        "price_36_months_amount" as price_36_months_amount,
        "price_36_months_currency" as price_36_months_currency,
        "price_6_months_amount" as price_6_months_amount,
        "price_6_months_currency" as price_6_months_currency,
        "price_purchase_amount" as price_purchase_amount,
        "price_purchase_currency" as price_purchase_currency,
        "tmp_unbundled_price_6_months_amount" as unbundled_price_6_months_amount,
        "tmp_unbundled_price_6_months_currency" as unbundled_price_6_months_currency,
        "tmp_unbundled_price_12_months_amount" as unbundled_price_12_months_amount,
        "tmp_unbundled_price_12_months_currency" as unbundled_price_12_months_currency,
        "tmp_unbundled_price_24_months_amount" as unbundled_price_24_months_amount,
        "tmp_unbundled_price_24_months_currency" as unbundled_price_24_months_currency,
        "tmp_unbundled_price_36_months_amount" as unbundled_price_36_months_amount,
        "tmp_unbundled_price_36_months_currency" as unbundled_price_36_months_currency,
        "tmp_unbundled_price_purchase_amount" as unbundled_price_purchase_amount,
        "tmp_unbundled_price_purchase_currency" as unbundled_price_purchase_currency,
        "product_brand" as product_brand,
        "product_category" as product_category,
        "product_id" as product_id,
        "product_is_active" as product_is_active,
        "product_name" as product_name,
        "product_tier" as product_tier,
        "recommended_retail_price_amount" as recommended_retail_price_amount,
        "recommended_retail_price_currency" as recommended_retail_price_currency,
        "sku" as sku,
        "updated_at" as updated_at,
        "variant_style" as variant_style,
        "was_custom_sourced" as was_custom_sourced,
        "allowed_acquisition_types" as allowed_acquisition_types,
        "allowed_rental_terms" as allowed_rental_terms

    from source

)

select * from final
