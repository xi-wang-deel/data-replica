-- dim_product_features

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['core', 'product_data_hub'],
  )
}}

with final as (
    select
        feature_uuid,
        feature_name,
        data_team_ownership,
        type,
        is_recommendable,
        is_revenue_generating,
        is_golden_deel_feature,
        adoption_threshold_definition,
        recommendation_ownership,
        category,
        product_definition
    from {{ ref('int_product_features') }}
)

select *
from final
