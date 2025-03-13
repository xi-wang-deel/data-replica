-- stg_data_science_deel__organization_product_recommendations_top5_daily.sql

{{ config(
    materialized = 'table',
    schema = 'data_science_deel',
    tags = ['ds_daily']
) }}

with final as (
    select
        -- IDs
        organization_id,

        -- Strings
        product,
        adoption_status,

        -- Numerics
        rank,
        row_number() over (partition by date(saved_at), organization_id, product order by rank asc) as rn, -- fix for duplicate recomendation records in the same date

        -- Dates
        saved_at::date as saved_date

    from {{ source('data_science', 'organization_product_recommendations_top5_daily') }}
)

select
    {{ dbt_utils.generate_surrogate_key(['organization_id', 'product', 'saved_date']) }} as unique_key,
    *
from final
where rn = 1
