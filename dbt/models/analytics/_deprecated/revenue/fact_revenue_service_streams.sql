--fact_revenue_service_streams
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue_service',
    tags = ['hourly', 'revenue'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        rs.revenue_stream_id,

        -- Strings
        rc.revenue_category,
        rs.revenue_stream,
        rs.general_description,

        -- Numerics

        -- Booleans
        rs.is_arr,
        rs.is_saas,
        rs.is_mrr

        -- Timestamps

        --JSON

    from
        {{ ref('stg_deel_revenue__revenue_service_streams') }} as rs
        left join {{ ref('stg_deel_revenue__revenue_service_categories') }} as rc
            on rc.revenue_stream_category_id = rs.revenue_stream_category_id
)

select *
from final
