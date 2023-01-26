{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    t.id as form_id,

    -- Strings
    iff(t.name in ('Employee Experience', 'HR Experience'), 'HR Experience', t.name) as name,
    t.display_name,

    -- Numerics


    -- Booleans
    t.end_user_visible as is_end_user_visible,
    t.active as is_active,

    -- Dates


    -- Timestamps
    t.updated_at,
    t.created_at

    -- Semi-structured data


from
     {{ source('zendesk_support', 'ticket_form_history') }} as t


