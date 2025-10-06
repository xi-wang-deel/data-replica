-- stg_front_deel__channel

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        a.id as channel_id,

        -- Strings
        a.address as channel_address,
        a.type as channel_type,
        a.send_as as channel_sender_email,


        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced,
        a._fivetran_deleted as fivetran_deleted,

        -- Semi-structured data
        a.settings as channel_settings

    from {{ source('front_deel', 'channel') }} as a
)

select *
from final
where fivetran_deleted = false
