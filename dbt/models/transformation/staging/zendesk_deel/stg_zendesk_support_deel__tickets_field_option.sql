{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    t.ticket_custom_field_id,

    -- Strings
    t.name,
    t.value,

    -- Numerics


    -- Booleans
    t.default as is_default

    -- Dates


    -- Timestamps


    -- Semi-structured data


from
     {{ source('zendesk_support', 'ticket_field_option') }} as t


