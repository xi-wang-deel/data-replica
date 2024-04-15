-- int_deel_card_cards.sql

{{
  config(
    materialized = 'view',
    unique_key = 'card_id',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

with cards as (
    select *
    from {{ ref('stg_deel_cards__cards') }}
),

joined_cards_with_users as (
    select c.*
    from cards as c
        inner join {{ ref('stg_deel_cards__users') }} as cu
            on c.card_user_id = cu.card_user_id
),

final as (
    select
        -- IDs
        card_id,
        card_user_id,
        external_card_id,
        logo_id,
        delivery_address_id,

        -- Strings
        issuer,
        name,
        pin,
        type,
        card_issuer,

        -- Numerics
        last_4,

        -- Booleans
        is_active,
        is_blocked,
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        expiration_date,
        termination_date,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from joined_cards_with_users
)

select *
from final
