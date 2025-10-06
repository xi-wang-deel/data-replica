-- stg_zendesk_support_deel__brands.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select
        -- IDs
        b.id as brand_id,

        -- Strings
        b.brand_url,
        b.name,
        b.subdomain,
        b.url,

        -- Numerics

        -- Booleans
        b.active as is_active,
        b.default as is_default

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from {{ source('zendesk_support', 'brand') }} as b
)

select *
from final
