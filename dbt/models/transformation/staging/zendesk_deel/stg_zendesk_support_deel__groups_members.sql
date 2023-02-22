{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    gm.id as group_member_id,
    gm.group_id,
    gm.user_id,

    -- Strings


    -- Numerics


    -- Booleans
    iff(gm.group_id in ('360007931978', '360007960678'), true, false) as is_support_agent,
    gm._fivetran_deleted

    -- Dates


    -- Timestamps


    -- Semi-structured data


from
     {{ source('zendesk_support', 'group_member') }} as gm


