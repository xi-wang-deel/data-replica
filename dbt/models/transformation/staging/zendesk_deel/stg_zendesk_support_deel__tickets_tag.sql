-- stg_zendesk_support_deel__tickets_tag.sql

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with base_ticket_tags as (
    select distinct
        t.id as ticket_id,
        tg.value::varchar as tag
    from {{ source('zendesk_support_stream', 'tickets') }} as t,
        lateral flatten(input => t.tags) as tg
),

final as (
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

    from base_ticket_tags
)

select *
from final
