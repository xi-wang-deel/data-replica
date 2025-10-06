-- stg_zendesk_support_deel__satisfaction_rating.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        sr.id as satisfaction_rating_id,
        sr.assignee_id,
        sr.requester_id,
        sr.ticket_id,

        -- Strings
        sr.score,
        sr.comment,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        sr.created_at

        -- Semi-structured data

    from {{ source('zendesk_support', 'satisfaction_rating') }} as sr
)

select *
from final
