-- int_deel_card_cards.sql

{{
  config(
    materialized = 'view',
    unique_key = 'card_id',
    schema = 'fintech',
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

approved_card_transactions as (
    select
        card_card_id,
        count(transaction_id) as num_approved_transactions
    from {{ ref('stg_deel_cards__transactions') }}
    where status = 'approved'
    group by 1
),

final as (
    select
        -- IDs
        joined.card_id,
        joined.card_user_id,
        joined.external_card_id,
        joined.logo_id,
        joined.delivery_address_id,

        -- Strings
        joined.issuer,
        joined.name,
        joined.pin,
        joined.type,
        joined.card_issuer,

        -- Numerics
        joined.last_4,
        coalesce(apc.num_approved_transactions, 0) as num_approved_transactions,

        -- Booleans
        joined.is_active,
        joined.is_blocked,
        joined._fivetran_deleted,

        -- Dates

        -- Timestamps
        joined.expiration_date,
        joined.termination_date,
        joined.created_at,
        joined.updated_at,
        joined.deleted_at,
        joined._fivetran_synced

        -- Semi-structured data

    from joined_cards_with_users as joined
        left join approved_card_transactions as apc
            on joined.card_id = apc.card_card_id
)

select *
from final
