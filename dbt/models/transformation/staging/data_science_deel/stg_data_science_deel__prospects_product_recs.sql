-- stg_data_science_deel__prospects_product_recs.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_monthly']
) }}

with final as (
    select distinct
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['country', 'country_code', 'company_size', 'product']) }} as unique_key,

        -- Strings
        country,
        country_code,
        company_size,
        product,
        explanation,

        -- Numbers
        popularity_score,

        -- Booleans

        -- Timestamps
        saved_at::date as saved_at

        -- Semi-structured
    from {{ source('data_science', 'prospects_product_recs') }}
)

select *
from final
