{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    t.field_id as admin_tag_id,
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
     {{ source('zendesk_support', 'ticket_field_admin_tag') }} as t


