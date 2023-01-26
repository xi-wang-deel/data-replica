{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    sr.assignee_id,
    sr.requester_id,
    sr.ticket_id,

    -- Strings
    sr.score,
    sr.comment,

    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps
    sr.created_at

    -- Semi-structured data


from
    {{ source('zendesk_support', 'satisfaction_rating') }} as sr


