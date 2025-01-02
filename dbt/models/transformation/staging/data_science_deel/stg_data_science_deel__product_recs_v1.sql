-- stg_data_science_deel__product_recs_v1

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'product']) }} as unique_key,
        organization_id,

        -- Strings
        product,

        -- Numbers
        recstrength,

        -- Booleans

        -- Timestamps
        saved_at::date as saved_at

        -- Semi-structured
    from {{ source('data_science', 'product_recs_v1') }}
)

select *
from final
