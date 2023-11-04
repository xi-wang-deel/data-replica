-- int_deel_card_deliveries.sql

{{
  config(
    materialized = 'table',
    unique_key = 'delivery_id',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

with deel_card_deliveries as (
    select *
    from {{ ref('stg_deel_cards__deliveries') }}
),

final as (
    select
        -- IDs
        delivery_id,
        card_id,
        recipient_id,
        delivery_address_id,

        -- Strings
        carrier,
        tracking_number,

        -- Numerics

        -- Booleans
        is_sent,
        is_delivered,

        -- Dates
        order_date,

        -- Timestamps
        sent_at,
        created_at,
        updated_at,
        deleted_at

        -- Semi-structured data
    from deel_card_deliveries
)

select *
from final
