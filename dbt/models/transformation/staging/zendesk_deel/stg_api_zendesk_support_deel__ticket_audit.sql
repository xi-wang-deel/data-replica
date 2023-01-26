{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"],
    unique_key = "audit_key",
) }}

select

    -- IDs
    audit_id,
    ticket_id,
    audit_key,
    author_id,

    -- Strings
    channel,

    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps
    created_at

    -- Semi-structured data


from
    {{ ref('zd_ticket_audit') }}


