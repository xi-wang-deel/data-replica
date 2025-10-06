-- int_product_features_revenue_streams
{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['core', 'product_data_hub'],
  )
}}

with final as (
    select
        pfrs.unique_key,
        pfrs.feature_name,
        pfrs.revenue_stream_code,
        rs.revenue_stream_id
    from {{ ref('stg_data_team__product_features_revenue_streams') }} as pfrs
        inner join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on pfrs.revenue_stream_code = rs.revenue_stream_code

)

select *
from final
