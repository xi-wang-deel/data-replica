-- int_deel_it_variants

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_variants as (

    select
        id,
        sku,
        style,
        size,
        is_active,
        availability,
        created_at,
        updated_at,
        product_id,
        organization_id,
        manufacturer_part_code,
        os,
        is_internal,
        internal_in_organization_id,
        allowed_acquisition_types,
        allowed_rental_terms,
        lower(manufacturer_part_code) like '%cto%' as was_custom_sourced

    from {{ ref('stg_deel_it_public__variants') }}

),

products as (

    select
        id as product_id,
        name as product_name,
        brand as product_brand,
        category as product_category,
        tier as product_tier,
        is_active as product_is_active,
        is_refurbished,
        is_marketplace
    from {{ ref('stg_deel_it_public__products') }}

),

variant_prices as (

    select
        id as variant_price_id,
        variant_id,
        created_date as variant_price_created_date,
        price_6_months_amount,
        price_6_months_currency,
        price_12_months_amount,
        price_12_months_currency,
        price_24_months_amount,
        price_24_months_currency,
        price_36_months_amount,
        price_36_months_currency,
        price_purchase_amount,
        price_purchase_currency,
        tmp_unbundled_price_6_months_amount,
        tmp_unbundled_price_6_months_currency,
        tmp_unbundled_price_12_months_amount,
        tmp_unbundled_price_12_months_currency,
        tmp_unbundled_price_24_months_amount,
        tmp_unbundled_price_24_months_currency,
        tmp_unbundled_price_36_months_amount,
        tmp_unbundled_price_36_months_currency,
        tmp_unbundled_price_purchase_amount,
        tmp_unbundled_price_purchase_currency,
        recommended_retail_price_amount,
        recommended_retail_price_currency
    from {{ ref('stg_deel_it_public__variant_prices') }}

),

organizations as (

    select
        id as organization_id,
        name as organization_name
    from {{ ref('stg_deel_it_public__organizations') }}

),

product_category_hierarchy as (

    select
        product_category,
        parent_product_category
    from {{ ref('stg_deel_it_public__product_category_hierarchy') }}

),

top_20_brands as (

    select
        variant_id,
        product_brand_top_20
    from {{ ref('int_deel_it_variant_brands_top_20') }}

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

variants as (

    select
        raw_variants.id,
        raw_variants.sku,
        coalesce(
            concat(raw_variants.style, ', ', raw_variants.size),
            raw_variants.style
        ) as variant_style,
        raw_variants.is_active,
        raw_variants.availability,
        raw_variants.created_at,
        raw_variants.updated_at,
        raw_variants.is_internal,
        raw_variants.was_custom_sourced,
        raw_variants.internal_in_organization_id,
        raw_variants.allowed_acquisition_types,
        raw_variants.allowed_rental_terms,
        products.product_id,
        products.product_is_active,
        organizations.organization_id,
        organizations.organization_name,
        products.product_name,
        products.product_brand,
        top_20_brands.product_brand_top_20,
        products.product_category,
        product_category_hierarchy.parent_product_category,
        coalesce(
            product_category_hierarchy.parent_product_category = 'devices',
            false
        ) as is_devices,
        case
            when product_category_hierarchy.parent_product_category = 'devices'
                then 'devices'
            else 'accessories'
        end as parent_product_category_group,
        products.product_tier,
        raw_variants.manufacturer_part_code,
        raw_variants.os,
        raw_variants.os as product_operating_system,
        coalesce(
            variant_prices.variant_price_created_date,  -- some variant price entries (always not device) have missing created_date so we fall back to when the variant was created
            cast(raw_variants.created_at as date),  -- some really old variants dont have a created_at at all
            cast(raw_variants.updated_at as date),  -- some variants have no time stamp whatsoever
            current_date()
        ) as variant_price_created_date,
        variant_prices.tmp_unbundled_price_purchase_amount as variant_price_rrp_amount,
        variant_prices.tmp_unbundled_price_purchase_currency as variant_price_rrp_currency,
        variant_prices.price_6_months_amount,
        variant_prices.price_6_months_currency,
        variant_prices.price_12_months_amount,
        variant_prices.price_12_months_currency,
        variant_prices.price_24_months_amount,
        variant_prices.price_24_months_currency,
        variant_prices.price_36_months_amount,
        variant_prices.price_36_months_currency,
        variant_prices.price_purchase_amount,
        variant_prices.price_purchase_currency,
        variant_prices.tmp_unbundled_price_6_months_amount,
        variant_prices.tmp_unbundled_price_6_months_currency,
        variant_prices.tmp_unbundled_price_12_months_amount,
        variant_prices.tmp_unbundled_price_12_months_currency,
        variant_prices.tmp_unbundled_price_24_months_amount,
        variant_prices.tmp_unbundled_price_24_months_currency,
        variant_prices.tmp_unbundled_price_36_months_amount,
        variant_prices.tmp_unbundled_price_36_months_currency,
        variant_prices.tmp_unbundled_price_purchase_amount,
        variant_prices.tmp_unbundled_price_purchase_currency,
        variant_prices.recommended_retail_price_amount,
        variant_prices.recommended_retail_price_currency,
        coalesce(
            (
                raw_variants.is_active = true
                and raw_variants.is_internal = false
                and (
                    lower(raw_variants.manufacturer_part_code) not like '%CTO%'
                    or raw_variants.manufacturer_part_code is null
                )
                and raw_variants.organization_id is null
                and products.is_refurbished = false
            ),
            false
        ) as is_commercial_catalogue,
        products.is_refurbished,
        products.is_marketplace
    from
        raw_variants
        inner join products
            on raw_variants.product_id = products.product_id
        left join organizations
            on raw_variants.organization_id = organizations.organization_id
        left join variant_prices
            on raw_variants.id = variant_prices.variant_id
        left join product_category_hierarchy
            on products.product_category = product_category_hierarchy.product_category
        left join top_20_brands
            on raw_variants.id = top_20_brands.variant_id

),

final as (

    select
        variants.*,
        (
            variants.tmp_unbundled_price_purchase_amount
            * fx_rates_to_gbp.rate
        ) as variant_price_rrp_gbp,
        (
            variants.tmp_unbundled_price_purchase_amount
            * fx_rates_to_usd.rate
        ) as variant_price_rrp_usd,
        (
            variants.tmp_unbundled_price_purchase_amount
            * fx_rates_to_eur.rate
        ) as variant_price_rrp_eur
    from
        variants
        left join
            fx_rates as fx_rates_to_gbp
            on
                variants.variant_price_created_date = fx_rates_to_gbp.apply_on
                and variants.tmp_unbundled_price_purchase_currency = fx_rates_to_gbp.from_currency
                and fx_rates_to_gbp.to_currency = 'GBP'
        left join
            fx_rates as fx_rates_to_usd
            on
                variants.variant_price_created_date = fx_rates_to_usd.apply_on
                and variants.tmp_unbundled_price_purchase_currency = fx_rates_to_usd.from_currency
                and fx_rates_to_usd.to_currency = 'USD'
        left join
            fx_rates as fx_rates_to_eur
            on
                variants.variant_price_created_date = fx_rates_to_eur.apply_on
                and variants.tmp_unbundled_price_purchase_currency = fx_rates_to_eur.from_currency
                and fx_rates_to_eur.to_currency = 'EUR'

)

select *
from final
