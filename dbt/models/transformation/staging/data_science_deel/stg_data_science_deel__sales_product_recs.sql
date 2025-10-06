-- stg_data_science_deel__sales_product_recs.sql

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
    from {{ source('data_science', 'sales_product_recs') }}

)

select *
from final
qualify row_number() over (partition by unique_key order by saved_at desc) = 1 -- temp hotifx
