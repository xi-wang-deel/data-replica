{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    id as custom_field_id,


    -- Strings
    title,
    type

    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps


    -- Semi-structured data


from {{ source('zendesk_support', 'ticket_custom_field') }}


