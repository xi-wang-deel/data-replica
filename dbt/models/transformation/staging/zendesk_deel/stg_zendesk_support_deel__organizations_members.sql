{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs


    -- Strings
    id as organization_member_id,
    user_id,
    organization_id

    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps


    -- Semi-structured data


from
     {{ source('zendesk_support', 'organization_member') }}


