-- int_pdh_unified.sql

{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['core', 'product_data_hub']
  )
}}

-- this model was introduced when we migrated the features to the new PDH framework (March 2025)
-- to do in the future: deprecate this model and use int_pdh_daily in downstream models instead (columns need to be
-- renamed accordingly)
with final as (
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
)

select *
from final
