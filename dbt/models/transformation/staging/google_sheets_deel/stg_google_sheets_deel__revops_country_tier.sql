-- stg_google_sheets_deel__revops_country_tier.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        -- Strings
        alpha_2,
        country as country_name,
        tier as sales_tier,
        subregion as sales_subregion,
        region as sales_region,
        sales_team
        -- Numerics
        -- Booleans
        -- Timestamps
        -- Semi-structured data
    from -- raw.google_sheets.cnty_tier_revops
        {{ source('google_sheets', 'cnty_tier_revops') }}
)

select *
from final
