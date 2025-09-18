-- stg_front_deel__message_recipient.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        a.message_id,
        a.contact_id,
        {{ dbt_utils.generate_surrogate_key(['a.message_id', 'a.contact_id', 'a.index']) }} as unique_key,

        -- Strings
        a.handle as message_recipient_account,
        a.role as message_recipient_role,

        -- Numerics
        a.index as message_recipient_index,

        -- Booleans
        iff(message_recipient_account like '%.%@deel.com', true, false) as is_deel_recipient,
        iff(message_recipient_account like '%.%@legalpad.io', true, false) as is_legalpad_recipient,

        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced

        -- Semi-structured data

    from {{ source('front_deel', 'message_recipient') }} as a
)

select *
from final
