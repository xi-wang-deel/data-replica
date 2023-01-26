{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    t.field_id as sf_team_size_category_id,
    t.ticket_id,

    -- Strings
    t.value,

    -- Numerics
    t.index

    -- Booleans


    -- Dates


    -- Timestamps


    -- Semi-structured data


from
     {{ source('zendesk_support', 'ticket_field_sf_team_size_category') }} as t


