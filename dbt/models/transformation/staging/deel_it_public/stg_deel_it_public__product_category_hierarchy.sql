-- stg_deel_it_public__product_category_hierarchy

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily'],
  )
}}

with final as (
    select
        product_category,
        parent_product_category,
        coalesce(parent_product_category = 'devices', false) as is_device
    from {{ source('deelit_public_stream', 'product_category_hierarchy') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
