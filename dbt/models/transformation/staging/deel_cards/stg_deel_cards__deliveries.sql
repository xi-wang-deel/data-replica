{{
  config(
    materialized = 'view',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id::int as delivery_id,
    cardid::int as card_id,
    recipientid::int as recipient_id,
    deliveryaddressid::int as delivery_address_id,

    -- Strings
    carrier::text as carrier,
    tracking_number::text as tracking_number,

    -- Numerics

    -- Booleans
    sent::boolean as is_sent,
    delivered::boolean as is_delivered,

    -- Dates
    orderdate::date as order_date,

    -- Timestamps
    sentat::timestamp_tz as sent_at,
    createdat::timestamp_tz as created_at,
    updatedat::timestamp_tz as updated_at,
    deletedat::timestamp_tz as deleted_at

    -- Semi-structured data
from {{ current_snapshot('deel_cards__deliveries_snapshot') }} -- TODO: fix active_snapshots() macro



