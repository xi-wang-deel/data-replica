-- stg_hofy_s3__purchase_contract.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_purchase_contracts') }}

),

final as (

    select
        "contract_id" as contract_id,
        "country_multiplier" as country_multiplier,
        "id" as id,
        "initial_service_addon_duration" as initial_service_addon_duration,
        "latest_service_addon_duration" as latest_service_addon_duration,
        "manufacturer_part_code" as manufacturer_part_code,
        "parent_product_category" as parent_product_category,
        "price_amount" as price_amount,
        "price_currency" as price_currency,
        "procurement_amount" as procurement_amount,
        "procurement_currency" as procurement_currency,
        "product_brand" as product_brand,
        "product_category" as product_category,
        "product_name" as product_name,
        "product_operating_system" as product_operating_system,
        "product_tier" as product_tier,
        "purchased_on" as purchased_on,
        "sku" as sku,
        "status" as status,
        "storefront_fee" as storefront_fee,
        "unit_price_amount" as unit_price_amount,
        "variant_id" as variant_id,
        "variant_style" as variant_style

    from source

)

select * from final
