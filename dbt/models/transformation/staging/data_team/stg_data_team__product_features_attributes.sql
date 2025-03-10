-- stg_data_team__product_features_attributes

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['daily']
) }}

with final as (
    select
        product_item_name,
        data_team_ownership,
        type,
        is_recommendable,
        is_golden_deel_feature,
        is_revenue_generating,
        adoption_threshold_definition,
        recommendation_ownership,
        category
    from {{ ref('product_features_attributes') }}
)

select *
from final
