-- stg_front_deel__comment

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        a.id as comment_id,
        a.conversation_id,
        a.author_id,

        -- Strings
        a.body as comment_body,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        a.posted_at as comment_posted_at,
        a._fivetran_synced as fivetran_synced

        -- Semi-structured data

    from {{ source('front_deel', 'comment') }} as a
)

select *
from final
