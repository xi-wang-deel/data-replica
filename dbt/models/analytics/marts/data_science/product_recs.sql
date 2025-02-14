-- product_recs.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_science',
    tags = ['ds_daily']
) }}

with final as (
    select
        -- IDs
        unique_key,
        organization_id,

        -- Strings
        product,
        adoption_status,
        ownership,
        explanation,

        -- Numbers
        recommendation_score,
        recommendation_rank,
        popularity_score,
        days_since_available,
        recency_boost_factor,

        -- Booleans
        is_adopted,

        -- Timestamps
        saved_at

        -- Semi-structured
    from {{ ref('int_data_science_deel__product_recs') }}
)

select *
from final
