-- stg_zendesk_support_deel__tickets_tag_history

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
        last_value(t.tagged) over (partition by t.ticket_id, t.tag order by t.updated) as is_still_tagged,

        -- Dates

        -- Timestamps
        t.updated::timestamp_tz as updated

        -- Semi-structured data

    from {{ source('zendesk_support', 'ticket_tag_history') }} as t
)

select *
from final
