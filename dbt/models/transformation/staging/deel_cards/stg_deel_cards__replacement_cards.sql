{{
  config(
    materialized = 'view',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id::int as replacement_card_id,
    original_card_id::int as original_card_id,
    virtual_replacement_card_id::int as virtual_replacement_card_id,
    physical_replacement_card_id::int as physical_replacement_card_id,

    -- Strings

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    physical_replacement_card_offer_rejected_at::timestamp_tz as physical_replacement_card_offer_rejected_at,
    created_at::timestamp_tz as created_at,
    updated_at::timestamp_tz as updated_at,
    deleted_at::timestamp_tz as deleted_at

    -- Semi-structured data
from {{ current_snapshot('deel_cards__replacement_cards_snapshot') }} -- TODO: fix active_snapshots() macro



