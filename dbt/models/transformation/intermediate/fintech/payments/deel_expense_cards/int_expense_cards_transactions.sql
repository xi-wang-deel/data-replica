-- int_expense_cards_transactions

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}


with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

transactions as (
    select *
    from {{ ref('stg_deel_expense_cards__transactions') }}
),

employees as (
    select *
    from {{ ref('stg_deel_expense_cards__employees') }}
),

final as (
    select
    -- IDs
        t.transaction_id,
        t.deel_card_tx_id,
        t.invoice_id,
        t.legal_entity_id,
        e.profile_id,
        t.payout_id,

        -- Strings
        t.status,
        t.transaction_type,
        t.currency,

        -- Numerics
        t.amount,
        iff(t.currency in ('USD', 'USDC'), 1, fx.fx_rate) as conversion_rate,
        round(t.amount / conversion_rate, 2) as amount_usd,
        -- Booleans

        -- Dates

        -- Timestamps
        t.created_at,
        t._fivetran_synced,
        t.updated_at

    -- Semi-structured data

    -- Other

    from transactions as t
        left join employees as e
            on t.employee_id = e.employee_id
        left join conversion as fx
            on
                t.currency = fx.to_currency
                and coalesce(t.created_at, t.updated_at)::date = fx.conversion_date
)

select *
from final
