{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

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


from
     {{ source('zendesk_support', 'brand') }} as b


