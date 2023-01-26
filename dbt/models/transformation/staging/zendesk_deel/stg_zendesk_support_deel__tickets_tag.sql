{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    tag.ticket_id,

    -- Strings
    tag.tag

    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps


    -- Semi-structured data


from
     {{ source('zendesk_support', 'ticket_tag') }} as tag


