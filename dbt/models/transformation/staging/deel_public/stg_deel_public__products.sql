-- stg_deel_public__products

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as product_id,

        -- Strings
        key,
        name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'products') }}
    where _fivetran_deleted = false
)

select *
from final
