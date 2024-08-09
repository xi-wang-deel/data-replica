--stg_deel_revenue__revenue_service_streams.sql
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
        id as revenue_stream_id,
        category_id as revenue_stream_category_id,

        -- Strings
        name as revenue_stream,
        general_description,
        pricing_description,
        bod_revenue_category as revenue_category,

        -- Numerics

        -- Booleans
        is_saas,
        is_mrr,
        is_arr,

        -- Timestamps
        created_at,
        updated_at

        --JSON

    from {{ source('deel_revenue', 'revenue_streams') }}
    where _fivetran_deleted = false
)

select *
from final
