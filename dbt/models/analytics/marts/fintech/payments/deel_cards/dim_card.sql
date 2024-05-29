-- dim_card.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_cards',
    tags = ['hourly']
) }}

with approved_card_transactions as (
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
        c.card_id,
        c.card_user_id,
        c.external_card_id,
        c.delivery_address_id,
        c.logo_id,

        -- Strings
        c.type,
        c.card_issuer,

        -- Numerics
        coalesce(apc.num_approved_transactions, 0) as num_approved_transactions,

        -- Booleans
        c.is_blocked,
        c.is_active,

        -- Dates

        -- Timestamps
        c.created_at

        -- Semi-structured data

    from
        {{ ref('int_deel_card_cards') }} as c
        left join approved_card_transactions as apc
            on c.card_id = apc.card_card_id
)

select *
from final
