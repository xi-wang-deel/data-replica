-- int_deel_card_replacement_cards.sql

{{
  config(
    materialized = 'table',
    unique_key = 'replacement_card_id',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

with deel_card_replacement_cards as (
    select *
    from {{ ref('stg_deel_cards__replacement_cards') }}
),

final as (
    select
        -- IDs
        replacement_card_id,
        original_card_id,
        virtual_replacement_card_id,
        physical_replacement_card_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        physical_replacement_card_offer_rejected_at,
        created_at,
        updated_at,
        deleted_at

        -- Semi-structured data
    from deel_card_replacement_cards
)

select *
from final
