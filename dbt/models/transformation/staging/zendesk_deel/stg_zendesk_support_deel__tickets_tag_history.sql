-- stg_zendesk_support_deel__tickets_tag_history.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        t.ticket_id,
        t.user_id,
        {{ dbt_utils.generate_surrogate_key(['t.ticket_id', 't.tag', 't.updated']) }} as unique_key,

        -- Strings
        t.tag,

        -- Numerics

        -- Booleans
        t.tagged as is_tagged,

        -- Dates

        -- Timestamps
        t.updated

        -- Semi-structured data

    from {{ source('zendesk_support', 'ticket_tag_history') }} as t
)

select *
from final
