-- stg_google_sheets_deel__mkt_country_tier.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        -- Strings
        country_alpha_2 as alpha_2,
        country_name,
        region_tier as mkt_region_tier
        -- Numerics
        -- Booleans
        -- Timestamps
        -- Semi-structured data
    from  --raw.google_sheets.dim_region_tiers
        {{ source('google_sheets', 'dim_region_tiers') }}
)

select *
from final
