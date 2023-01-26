{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    t.ticket_id,
    t.user_id,

    -- Strings
    t.field_name,
    t.value,

    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps
    t.updated

    -- Semi-structured data


from
     {{ source('zendesk_support', 'ticket_field_history') }} as t

