-- stg_data_team__product_features_revenue_streams

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['daily']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['feature_name', 'revenue_stream_code']) }} as unique_key,
        feature_name,
        revenue_stream_code
    from {{ ref('product_features_revenue_streams') }}
)

select *
from final
