-- stg_front_deel__conversation_inbox.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front']
) }}

with final as (
    select
        -- IDs
        a.conversation_id,
        a.inbox_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced

        -- Semi-structured data

    from {{ source('front_deel', 'conversation_inbox') }} as a
)

select *
from final
