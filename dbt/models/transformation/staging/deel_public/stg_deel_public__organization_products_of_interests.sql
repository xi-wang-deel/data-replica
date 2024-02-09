-- stg_deel_public__organization_products_of_interests

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'product_of_interest_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs

        id as product_of_interest_id,
        organization_id,
        created_by_id,
        -- Strings

        product as product_name,
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_public', 'organization_products_of_interests') }}
    where
        _fivetran_deleted = false
)

select *
from final
