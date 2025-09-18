-- stg_front_deel__inbox

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        a.id as inbox_id,

        -- Strings
        a.address as inbox_address,
        a.type as inbox_type,
        a.name as inbox_name,
        a.send_as as inbox_sender_account,

        -- Numerics

        -- Booleans
        iff(inbox_address like '%.%@deel.com', true, false) as is_deeler_personal_inbox,
        iff(inbox_address like '%.%@legalpad.io', true, false) as is_legalpad_personal_inbox,

        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced,
        a._fivetran_deleted as fivetran_deleted

        -- Semi-structured data

    from {{ source('front_deel', 'inbox') }} as a
)

select *
from final
where fivetran_deleted = false
