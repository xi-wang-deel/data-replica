-- stg_deel_offer_letter_stream__offer_letter_events

{{
  config(
    materialized = 'view',
    schema = 'deel_offer_letter_stream',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as offer_letter_event_id,

        -- IDs
        changed_by_profile_id,
        offer_letter_id,

        -- Strings
        status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Semi-structured data

        -- Other
        updated_at,
        created_at

    from {{ source('deel_offer_letter_stream', 'offer_letter_events') }}
    where "_meta/op" != 'd'
)

select *
from final
