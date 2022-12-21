{{
  config(
    materialized = 'table',
    unique_key = 'payment_id',
    schema = 'payments',
    tags = ['hourly']
  )
}}

with payments as (
    select *
    from {{ ref('stg_deel_payments__payment') }}
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
)

select
    -- IDs
    p.payment_id,
    p.transaction_id,
    p.provider_ref,
    p.beneficiary_swift,
    p.intermediary_swift,

    -- Strings
    p.status,
    p.provider,
    p.country,
    p.bank_data_currency,
    p.currency,
    p.to_currency,
    p.fx_rate_currency,
    p.settlement_currency,
    p.legal_type,

    -- Numerics
    c.fx_rate as fx_rate_usd,
    p.amount,
    p.amount / p.fx_rate_currency as to_currency_amount,
    p.amount / fx_rate_usd as amount_usd,
    p.settlement_amount,
    p.settlement_amount / cs.fx_rate as settlement_amount_usd,
    p.fees_exchange_fixed,
    p.fees_exchange_variable,
    p.fees_exchange_total,
    p.fees_fx_spread,
    p.fees_provider_cost_transaction,
    p.fees_user_rate,

    -- Booleans
    p.is_error,
    p.error_message,

    -- Dates

    -- Timestamps
    p.created_at,
    p.updated_at

    -- Semi-structured data
from
    payments as p
    left join conversion as c
        on p.created_at::date = c.conversion_date
        and p.currency = c.to_currency
    left join conversion as cs
        on p.created_at::date = cs.conversion_date
        and p.settlement_currency = cs.to_currency
