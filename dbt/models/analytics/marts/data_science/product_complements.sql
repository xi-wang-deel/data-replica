-- product_complements.sql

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
        product_1,
        product_2,

        -- Numbers
        popularity_percent,

        -- Booleans

        -- Timestamps
        saved_at

        -- Semi-structured
    from {{ ref('stg_data_science_deel__product_complements') }}
)

select *
from final
