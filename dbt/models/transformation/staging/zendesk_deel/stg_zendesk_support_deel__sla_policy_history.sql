{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    id as sla_policy_id,

    -- Strings
    title,
    description,

    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps
    updated_at,
    created_at

    -- Semi-structured data


from
     {{ source('zendesk_support', 'sla_policy_history') }}


