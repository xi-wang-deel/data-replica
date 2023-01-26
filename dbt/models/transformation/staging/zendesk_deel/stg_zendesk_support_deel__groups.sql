{{ config(
    materialized = "view",
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    -- IDs
    id as group_id,

    -- Strings
    name,
    url,

    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps
    created_at,
    updated_at

    -- Semi-structured data


/*from {{ source('zendesk_support', 'group') }}*/
from
     raw.zendesk_support."GROUP" ---jinja for group fails so we use this

