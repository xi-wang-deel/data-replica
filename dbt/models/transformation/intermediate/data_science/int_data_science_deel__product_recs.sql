-- int_data_science_deel__product_recs.sql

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
        ownership,
        explanation,

        -- Booleans
        iff(adoption_status = 'adopted', true, false) as is_adopted,

        -- Numbers
        recommendation_score,
        iff(is_adopted = false, row_number() over (partition by organization_id, is_adopted order by recommendation_score desc), null)
            as recommendation_rank,
        popularity_score,
        days_since_available,
        recency_boost_factor,

        -- Timestamps
        saved_at

        -- Semi-structured
    from {{ ref('stg_data_science_deel__product_recs') }}
)

select *
from final
