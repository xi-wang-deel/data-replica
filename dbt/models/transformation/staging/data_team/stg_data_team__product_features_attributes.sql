-- stg_data_team__product_features_attributes.sql

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['daily']
) }}

with final as (
    select
        product_item_name,
        category,
        type,
        data_team_ownership,
        is_recommendable,
        is_golden_deel_feature,
        is_revenue_generating,
        recommendation_ownership,
        adoption_threshold_definition,
        product_definition 
    from {{ ref('product_features_attributes') }}
)

select *
from final
