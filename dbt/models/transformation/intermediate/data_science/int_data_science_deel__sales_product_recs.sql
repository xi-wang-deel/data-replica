-- int_data_science_deel__sales_product_recs.sql

{{ config(
    materialized = 'table',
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
        explanation,

        -- Booleans
        iff(adoption_status = 'purchased', true, false) as is_purchased,

        -- Numbers
        recommendation_score,
        iff(is_purchased = false, row_number() over (partition by organization_id, is_purchased order by recommendation_score desc), null)
            as recommendation_rank,
        popularity_score,
        days_since_available,
        recency_boost_factor,

        -- Timestamps
        saved_at

        -- Semi-structured
    from {{ ref('stg_data_science_deel__sales_product_recs') }}
)

select *
from final
