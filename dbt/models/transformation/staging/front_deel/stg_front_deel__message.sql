-- stg_front_deel__message.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front']
) }}

with final as (
    select
        -- IDs
        a.id as message_id,
        a.conversation_id,
        a.author_id,

        -- Strings
        a.type as message_type,
        a.blurb as message_blurb,
        a.body as message_body,

        -- Numerics

        -- Booleans
        a.is_inbound as is_message_inbound,

        -- Dates

        -- Timestamps
        a.created_at as message_created_at,
        a._fivetran_synced as fivetran_synced

        -- Semi-structured data

    from {{ source('front_deel', 'message') }} as a
)

select *
from final
