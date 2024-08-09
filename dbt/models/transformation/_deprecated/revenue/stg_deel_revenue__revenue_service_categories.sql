--stg_deel_revenue__revenue_service_categories.aql
{{
  config(
    materialized = 'view',
    schema = 'deel_revenue',
    tags = ['hourly', 'revenue'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as revenue_stream_category_id,

        -- Strings
        name as revenue_category,

        -- Numerics

        -- Booleans

        -- Timestamps
        created_at,
        updated_at

        --JSON

    from {{ source('deel_revenue', 'revenue_stream_categories') }}
    where _fivetran_deleted = false
)

select *
from final
