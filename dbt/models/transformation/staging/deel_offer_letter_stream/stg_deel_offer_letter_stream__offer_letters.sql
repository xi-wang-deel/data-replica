-- stg_deel_offer_letter_stream__offer_letters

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
        id as offer_letter_id,

        -- IDs
        organization_id,
        contract_id,

        -- Strings
        file_key,
        status,
        experience,
        cancel_reason,

        -- Numerics

        -- Booleans

        -- Dates

        -- Semi-structured data

        -- Other
        expires_at,
        created_at,
        updated_at

    from {{ source('deel_offer_letter_stream', 'offer_letters') }}
    where "_meta/op" != 'd'
)

select *
from final
