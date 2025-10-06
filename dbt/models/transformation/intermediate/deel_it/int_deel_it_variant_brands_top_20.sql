-- int_deel_it_variant_brands_top_20

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with products as (

    select
        id as product_id,
        brand as product_brand
    from {{ ref('stg_deel_it_public__products') }}

),

variants as (

    select
        variants.id as variant_id,
        products.product_brand
    from {{ ref('stg_deel_it_public__variants') }} as variants
        inner join products
            on variants.product_id = products.product_id

),

items as (

    select
        items.id as item_id,
        variants.product_brand
    from {{ ref('stg_deel_it_public__items') }} as items
        inner join variants
            on items.variant_id = variants.variant_id

),

top_20_brands as (

    select
        items.product_brand,
        count(distinct items.item_id) as count_items
    from items
    group by items.product_brand
    order by count_items desc
    limit 20

),

final as (

    select
        variants.variant_id,
        case
            when
                variants.product_brand in (
                    select top_20_brands.product_brand
                    from top_20_brands
                )
                then variants.product_brand
            else 'Other'
        end as product_brand_top_20
    from
        variants

)

select *
from final
