-- stg_deel_cdd__product_requirements

{{
  config(
    materialized = 'view',
    schema = 'deel_cdd',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as product_requirement_id,

        -- IDs

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        updated_at,
        created_at,

        -- Semi-structured data
        products_config

        -- Other

    from {{ source('deel_cdd', 'product_requirements') }}
    where _fivetran_deleted = false
)

select *
from final
