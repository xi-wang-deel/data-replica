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
        type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated

        -- Semi-structured data

    from {{ source('zendesk_support_stream', 'ticket_fields') }}
)

select *
from final
