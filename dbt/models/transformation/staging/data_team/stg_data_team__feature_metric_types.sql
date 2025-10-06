-- stg_data_team__feature_metric_types.sql

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['daily']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['feature_type', 'metric_category']) }} as unique_key,
        feature_type,
        metric_category
    from {{ ref('feature_metric_types') }}
) 

select *
from final
