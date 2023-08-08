-- stg_zendesk_support_deel__tickets_custom_fields.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        id as custom_field_id,

        -- Strings
        title,
        type

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from {{ source('zendesk_support', 'ticket_custom_field') }}
)

select *
from final
