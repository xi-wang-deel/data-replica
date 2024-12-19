-- stg_data_team__product_features.sql

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as product_feature_id,
        feature_uuid,

        -- Strings
        product_item_name as feature_name,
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

    from {{ source('data_team', 'manual_product_feature_ssot') }}
)

select *
from final
