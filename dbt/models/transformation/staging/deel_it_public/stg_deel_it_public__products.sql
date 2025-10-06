-- stg_deel_it_public__products

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        id,
        name,
        brand,
        is_active,
        category,
        description,
        created_at,
        created_by,
        updated_at,
        updated_by,
        is_internal,
        tier,
        internal_in_organization_id,
        coalesce(is_refurbished, false) as is_refurbished,
        coalesce(is_marketplace, false) as is_marketplace
    from {{ source('deelit_public_stream', 'products') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
