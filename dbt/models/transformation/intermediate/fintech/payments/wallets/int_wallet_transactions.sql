-- int_wallet_transactions

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with transactions as (
    select *
    from {{ ref('stg_deel_public__wallet_transactions') }}
    -- temp fix , duplicate transaction_id = 59269041 in db , will remove after talking with engineering
    qualify row_number() over (partition by transaction_id order by created_at desc) = 1
),

wallet_transactions as (
    select
        t.transaction_id,
        w.wallet_id,
        w.wallet_transaction_id,
        t.profile_id,
        t.contract_id,
        case
            when w.transaction_type = 'BALANCE_MIGRATION' then 'balance_migration'
            else t.transaction_type
        end as transaction_type,
        t.currency,
        w.status,
        case
            when w.transaction_type = 'BALANCE_MIGRATION' then abs(t.amount)
            else t.amount
        end as amount,
        t.created_at,
        t.updated_at
    from {{ ref('stg_deel_public__transactions') }} as t
        inner join transactions as w
            on t.transaction_id = w.transaction_id

    union all

    select
        t.transaction_id,
        w.wallet_id,
        null as wallet_transaction_id,
        t.profile_id,
        t.contract_id,
        t.transaction_type,
        t.currency,
        payment.status,
        t.amount,
        t.created_at,
        t.updated_at
    from {{ ref('stg_deel_public__transactions') }} as t
        inner join {{ ref('base_deel_payments__payment') }} as payment
            on t.transaction_id = try_to_numeric(payment.client_ref)
        inner join {{ ref('stg_deel_payments__method') }} as method
            on
                payment.method_uuid = method.payment_method_uuid
                and method.provider = 'ALVIERE'
                and method.client_type = 'CONTRACTOR_V1'
        left join {{ ref('stg_deel_public__wallets') }} as w
            on t.profile_id = w.profile_id

),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

final as (
    select
        -- IDs
        t.transaction_id,
        t.wallet_id,
        t.wallet_transaction_id,
        t.profile_id,
        t.contract_id,
        -- Strings
        t.transaction_type,
        t.currency,
        t.status,
        -- Numerics
        t.amount,
        iff(t.currency in ('USD', 'USDC'), 1, fx.fx_rate)::numeric(38, 8) as currency_fx_rate,
        round(t.amount / currency_fx_rate, 2) as amount_usd,
        -- Booleans
        -- Integers
        -- Timestamps
        t.created_at,
        t.updated_at
    from wallet_transactions as t
        left join conversion as fx
            on
                t.currency = fx.to_currency
                and t.created_at::date = fx.conversion_date
)

select *
from final
