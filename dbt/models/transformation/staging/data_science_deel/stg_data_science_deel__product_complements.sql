-- stg_data_science_deel__product_complements.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_monthly']
) }}

with final as (
    select distinct
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['product_1', 'product_2']) }} as unique_key,

        -- Strings
        product_1,
        product_2,

        -- Numbers
        popularity_percent,

        -- Booleans

        -- Timestamps
        saved_at::date as saved_at

        -- Semi-structured
    from {{ source('data_science', 'product_complements') }}
)

select *
from final
