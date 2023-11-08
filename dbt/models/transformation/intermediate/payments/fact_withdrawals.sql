-- fact_withdrawals.sql

{{
  config(
    materialized = 'table',
    unique_key = 'withdrawal_id',
    schema = 'payments',
    tags = ['hourly']
  )
}}

with withdrawals as (
    select *
    from {{ ref('stg_deel_public__withdrawal') }}
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

transactions as (
    select *
    from {{ ref('int_transactions') }}
),

payments as (
    select *
    from {{ ref('stg_deel_payments__payment') }}
    where payment_id not in (3713733, 3908568) -- temp solution for a data type change for the transaction column -- todo: remove this filter
),

first_cancelled_or_failed_updated_at as (
    select
        id as withdrawal_id,
        min(updated_at) as first_ever_failed_cancelled_at
    from {{ ref('deel_public__withdrawals_snapshot') }}
    where status in ('cancelled', 'failed')
    group by 1
),

first_paid_at as (
    select
        id as withdrawal_id,
        min(paid_at) as first_ever_paid_at
    from {{ ref('deel_public__withdrawals_snapshot') }}
    where status = 'paid'
    group by 1
),

final as (
    select
        -- IDs
        w.withdrawal_id,
        w.automation_rule_id,
        w.transaction_id,
        w.external_transaction_id,
        t.profile_id as withdrawer_profile_id,
        w.account_number,
        w.withdrawal_method,
        w.client_method,
        w.payments_method_uuid,

        -- Strings
        w.status,
        w.reference,
        w.payment_method,
        w.used_psp,
        w.purpose,
        w.approval_required_reason,
        w.type,
        w.city,
        w.state,
        w.post_code,
        w.country,
        w.currency,
        w.settlement_currency,
        t.currency as transaction_currency,
        iff((w.used_psp = 'coinbase' or w.payment_method = 'coinbase'), w.currency, t.currency) as transaction_currency_with_crypto,
        iff(t.currency in ('USD', 'USDC'), 1, ifnull(w.rates['rates'][t.currency], c.fx_rate))::numeric(38, 8) as conversion_rate,
        {{ generate_custom_payment_method_name() }} as custom_payment_method,

        -- Numerics
        w.settlement_amount,
        w.revenue,
        (t.amount * -1) as transaction_amount,
        round(abs(t.amount / conversion_rate), 2) as withdrawal_amount_usd,

        -- Booleans
        w.skip_fees,

        -- Dates

        -- Timestamps
        w.paid_at,
        w.created_at,
        w.updated_at,
        fco.first_ever_failed_cancelled_at,
        fpa.first_ever_paid_at

        -- Semi-structured data
    from
        withdrawals as w
        left join transactions as t
            on t.transaction_id = w.transaction_id
        left join conversion as c
            on c.to_currency = t.currency
            and c.conversion_date = t.created_at::date
        left join first_cancelled_or_failed_updated_at as fco
            on fco.withdrawal_id = w.withdrawal_id
        left join first_paid_at as fpa
            on fpa.withdrawal_id = w.withdrawal_id
        left join payments as p
            on w.transaction_id = p.transaction_id
    where {{ filter_out_test_data(profile_id_field = 't.profile_id') }}
)

select *
from final
