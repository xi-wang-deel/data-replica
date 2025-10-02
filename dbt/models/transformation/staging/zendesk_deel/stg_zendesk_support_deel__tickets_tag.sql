-- stg_zendesk_support_deel__tickets_tag.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ticket_id', 'tag']) }} as unique_key,
        ticket_id,

        -- Strings
        tag

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from {{ source('zendesk_support', 'ticket_tag') }}
)

select *
from final
