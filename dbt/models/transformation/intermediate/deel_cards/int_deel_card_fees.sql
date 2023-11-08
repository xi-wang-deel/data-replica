-- int_deel_card_fees.sql

{{
  config(
    materialized = 'view',
    unique_key = 'fee_id',
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

with fees as (
    select *
    from {{ ref('stg_deel_cards__fees') }}
),

joined_fees_with_cards as (
    select f.*
    from fees as f
        inner join {{ ref('int_deel_card_cards') }} as c
            on f.card_id = c.card_id
),

final as (
    select
        -- IDs
        fee_id,
        card_id,

        -- Strings
        description,
        currency,

        -- Numerics
        amount,

        -- Booleans
        is_paid,

        -- Dates

        -- Timestamps
        payment_date,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from joined_fees_with_cards
)

select *
from final
