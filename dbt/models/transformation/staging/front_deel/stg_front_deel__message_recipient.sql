-- stg_front_deel__message_recipient.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front']
) }}

with final as (
    select
        -- IDs
        a.message_id,
        a.contact_id,

        -- Strings
        a.handle as message_recipient_account,
        a.role as message_recipient_role,

        -- Numerics
        a.index as message_recipient_index,

        -- Booleans

        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced

        -- Semi-structured data

    from {{ source('front_deel', 'message_recipient') }} as a
)

select *
from final
