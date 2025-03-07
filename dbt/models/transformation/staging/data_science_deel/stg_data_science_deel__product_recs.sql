-- stg_data_science_deel__product_recs.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'product', 'saved_at']) }} as unique_key,
        organization_id,

        -- Strings
        product,
        adoption_status,
        recommendation_ownership as ownership,
        explanation,

        -- Numbers
        recommendation_score,
        popularity_score,
        days_since_available,
        recency_boost_factor,

        -- Booleans

        -- Timestamps
        saved_at::date as saved_at

        -- Semi-structured
    from {{ source('data_science', 'product_recs') }}
)

select *
from final
