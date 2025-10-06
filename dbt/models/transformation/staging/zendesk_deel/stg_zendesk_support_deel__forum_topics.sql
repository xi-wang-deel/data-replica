-- stg_zendesk_support_deel__forum_topics.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        id as forum_topic_id,

        -- Strings
        name,
        description

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from {{ source('zendesk_support', 'forum_topic') }}
)

select *
from final
