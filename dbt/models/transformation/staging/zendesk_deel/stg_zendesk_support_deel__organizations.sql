-- stg_zendesk_support_deel__organizations.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        id as organization_id,
        external_id,
        flow_document:group_id::number as group_id,

        -- Strings
        details,
        name,
        notes,
        url,

        -- Numerics

        -- Booleans
        shared_comments as is_shared_comments,
        shared_tickets as is_shared_tickets,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('zendesk_support_stream', 'organizations') }}
)

select *
from final
