-- stg_zendesk_support_deel__tickets_tag.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['tag.ticket_id', 'tag.tag']) }} as unique_key,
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
