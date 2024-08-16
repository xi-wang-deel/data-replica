-- dim_product_features

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['daily', 'core', 'product_usage'],
  )
}}

with final as (
    select
        feature_name,
        is_recommendable
    from {{ ref('export__dim_product_features') }}
)

select *
from final
