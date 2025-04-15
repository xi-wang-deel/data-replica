-- fact_organization_product_features_usage_monthly.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['core', 'product_data_hub']
  )
}}

with final as (
    select
        unique_key,
        reporting_month,
        organization_id,
        feature_category,
        feature_name,
        metric_category,
        input_metric_1_name,
        input_metric_2_name,
        output_metric_name,
        input_metric_1,
        input_metric_2,
        output_metric,
        adoption_status,
        is_adopted
    from {{ ref('int_organization_product_features_usage_monthly') }}
    where feature_category <> 'temp_hr_habit_calculation'
)

select *
from final
