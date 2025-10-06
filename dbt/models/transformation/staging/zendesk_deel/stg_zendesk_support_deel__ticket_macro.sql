-- stg_zendesk_support_deel__ticket_macro.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select
        -- IDs
        id as macro_id,

        -- Strings
        title as macro_title,
        description as macro_description,
        url as macro_url,
        -- Numerics

        -- Booleans
        active as is_active,
        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('zendesk_support', 'macro') }}
)

select *
from final
