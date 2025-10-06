-- stg_deel_it_public__variants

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
        product_id,
        sku,
        is_active,
        size,
        style,
        product_image_id,
        manufacturer_part_code,
        availability,
        organization_id,
        created_at,
        created_by,
        updated_at,
        updated_by,
        os,
        is_internal,
        variant_price_id,
        internal_in_organization_id,
        allowed_acquisition_types,
        allowed_rental_terms
    from {{ source('deelit_public_stream', 'variants') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
