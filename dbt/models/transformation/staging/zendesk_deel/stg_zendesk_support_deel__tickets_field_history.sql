-- stg_zendesk_support_deel__tickets_field_history.sql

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

        -- Strings
        t.field_name,
        t.value,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        t.updated

        -- Semi-structured data

    from {{ source('zendesk_support', 'ticket_field_history') }} as t
)

select *
from final
