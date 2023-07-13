-- stg_zendesk_support_deel__tickets_tag.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        tag.ticket_id,

        -- Strings
        tag.tag

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from {{ source('zendesk_support', 'ticket_tag') }} as tag
)

select *
from final
