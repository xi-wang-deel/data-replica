{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    ticket_id,
    sla_policy_id,

    -- Strings


    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps
    policy_applied_at

    -- Semi-structured data


from
     {{ source('zendesk_support', 'ticket_sla_policy') }}


