-- int_pdh_unified.sql

{{
  config(
    materialized = 'table',
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'core',
    tags = ['core', 'product_data_hub']
  )
}}

with old_framework as (
    select
        pdh.unique_key,
        pdh.reporting_date,
        pdh.organization_id,
        pdh.feature_category,
        pdh.feature_name,
        'adoption' as metric_category,
        pdh.input_metric_1_name,
        pdh.input_metric_2_name,
        pdh.output_metric_name,
        pdh.input_metric_1,
        pdh.input_metric_2,
        pdh.output_metric,
        pdh.adoption_status,
        pdh.is_adopted
    from {{ ref('int_organization_product_features_usage_daily') }} as pdh
        inner join {{ ref('int_product_features') }} as pf on pdh.feature_name = pf.feature_name
    where not pf.is_migrated
),

new_framework as (
    select
        pdh.unique_key,
        pdh.reporting_date,
        pdh.organization_id,
        pdh.feature_category,
        pdh.feature_name,
        pdh.metric_category,
        null::varchar as input_metric_1_name,
        null::varchar as input_metric_2_name,
        pdh.metric_name as output_metric_name,
        null::numeric as input_metric_1,
        null::numeric as input_metric_2,
        pdh.metric_value as output_metric,
        pdh.feature_metric_status as adoption_status,
        pdh.is_observed as is_adopted
    from {{ ref('int_pdh_daily') }} as pdh
        inner join {{ ref('int_product_features') }} as pf on pdh.feature_name = pf.feature_name
    where
        pf.is_migrated
),

unioned as (
    select * from old_framework
    union all
    select * from new_framework
)

select *
from unioned
