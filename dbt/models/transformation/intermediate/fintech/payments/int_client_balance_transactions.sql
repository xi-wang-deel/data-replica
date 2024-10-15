-- int_client_balance_transactions.sql

{{
  config(
    materialized = 'table',
    unique_key = 'client_balance_transaction_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with client_balance_transactions as (
    select
        client_balance_transaction_id,
        organization_id,
        item_id,

        client_balance_transaction_oid,
        idempotency_key,
        currency,
        type,

        amount,
        available_at,
        created_at,
        cancelled_at

    from {{ ref('stg_deel_public__client_balance_transactions') }}
),

notional_interest_daily_rates as (
    select
        date,
        currency,
        credit_base_rate::float as notional_credit_base_rate,
        debit_base_rate::float as notional_debit_base_rate,
        max(date) over (partition by currency) = date as is_last_rate
    from {{ ref('stg_api__notional_interest_rates') }}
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
        cbt.client_balance_transaction_id,
        cbt.organization_id,
        cbt.item_id,

        -- Strings
        cbt.client_balance_transaction_oid,
        cbt.idempotency_key,
        cbt.currency,
        cbt.type,

        -- Numerics
        cbt.amount,
        div0null(cbt.amount, c.fx_rate) as amount_usd,
        coalesce(nidr.notional_credit_base_rate, nidrm.notional_credit_base_rate) / 100 as notional_credit_base_rate,
        coalesce(nidr.notional_debit_base_rate, nidrm.notional_debit_base_rate) / 100 as notional_debit_base_rate,

        -- Booleans

        -- Dates

        -- Timestamps
        cbt.available_at,
        cbt.created_at,
        cbt.cancelled_at

        -- Semi-structured data
    from client_balance_transactions as cbt
        left join conversion as c
            on
                cbt.created_at::date = c.conversion_date
                and cbt.currency = c.to_currency
        left join notional_interest_daily_rates as nidr
            on
                cbt.currency = nidr.currency
                and cbt.created_at::date = nidr.date
        left join notional_interest_daily_rates as nidrm
            on
                cbt.currency = nidrm.currency
                and cbt.created_at::date > nidrm.date
                and nidrm.is_last_rate = true
)

select * from final
