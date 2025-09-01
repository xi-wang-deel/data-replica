-- stg_deel_offer_letter_stream__offer_letter_options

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
        id as offer_letter_option_id,

        -- IDs
        hide_fields,
        offer_letter_id,

        -- Strings
        logo_url,

        -- Numerics

        -- Booleans

        -- Dates


        -- Semi-structured data

        -- Other
        created_at,
        updated_at

    from {{ source('deel_offer_letter_stream', 'offer_letter_options') }}
    where "_meta/op" != 'd'
)

select *
from final
