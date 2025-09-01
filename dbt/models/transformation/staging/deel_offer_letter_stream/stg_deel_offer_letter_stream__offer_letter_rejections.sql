-- stg_deel_offer_letter_stream__offer_letter_rejections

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
        id as offer_letter_rejection_id,

        -- IDs
        offer_letter_id,

        -- Strings
        reason,

        -- Numerics

        -- Booleans

        -- Dates

        -- Semi-structured data

        -- Other
        updated_at,
        created_at

    from {{ source('deel_offer_letter_stream', 'offer_letter_rejections') }}
    where "_meta/op" != 'd'
)

select *
from final
