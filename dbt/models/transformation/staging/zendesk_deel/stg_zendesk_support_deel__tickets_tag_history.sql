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
    t.tag,

    -- Numerics


    -- Booleans
    t.tagged as is_tagged,

    -- Dates


    -- Timestamps
    t.updated

    -- Semi-structured data


from
     {{ source('zendesk_support', 'ticket_tag_history') }} as t

