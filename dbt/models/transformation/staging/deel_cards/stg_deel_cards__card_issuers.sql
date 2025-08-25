-- stg_deel_cards__card_issuers.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as card_issuer_id,

        -- Strings
        issuer,
        issuer_account,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_cards_stream', 'card_issuers') }}
    where "_meta/op" != 'd'
)

select *
from final
