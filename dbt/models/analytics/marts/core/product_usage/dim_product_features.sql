-- dim_product_features

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['daily', 'core', 'product_data_hub'],
  )
}}

with final as (
    select
        -- IDs
        product_feature_id,
        feature_uuid,

        -- Strings
        feature_name,
        ownership,
        adoption_threshold_definition,

        -- Booleans
        is_recommendable,
        is_revenue_generating,
        is_golden_deel_feature,

        -- Timestamps
        created_at,

        -- Semi-structured
        dependent_on_features_list
    from {{ ref('stg_data_team__product_features') }}
)

select *
from final
