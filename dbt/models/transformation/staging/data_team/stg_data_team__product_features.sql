-- stg_data_team__product_features.sql

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['hourly']
) }}

with final as (
    select
        feature_uuid,
        product_item_name as feature_name,
    from {{ source('data_team', 'manual_product_feature_ssot') }}
)

select *
from final
