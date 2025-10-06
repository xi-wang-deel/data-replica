-- int_product_features.sql
{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['core', 'product_data_hub']
  )
}}


select
    ssot.feature_uuid,
    att.product_item_name as feature_name,
    att.category,
    att.type,
    att.data_team_ownership,
    att.is_recommendable,
    att.is_golden_deel_feature,
    att.is_revenue_generating,
    att.recommendation_ownership,
    att.adoption_threshold_definition,
    att.product_definition
from {{ ref('stg_data_team__product_features') }} as ssot
    inner join {{ ref('stg_data_team__product_features_attributes') }} as att on ssot.feature_name = att.product_item_name
