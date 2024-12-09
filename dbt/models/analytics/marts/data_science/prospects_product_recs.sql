-- prospects_product_recs.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_science',
    tags = ['ds_monthly']
) }}

with final as (
    select
        -- IDs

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
        saved_at

        -- Semi-structured
    from {{ ref('stg_data_science_deel__prospects_product_recs') }}
)

select *
from final
