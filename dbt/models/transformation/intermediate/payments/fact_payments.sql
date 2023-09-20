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

withdrawal_notifications as (
    select
        payment_id,

        notification_type,
        payment_status,

        created_at,
        updated_at
    from {{ ref('stg_deel_payments__withdrawal_notification') }}
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

payment_first_succeeds as (
    select
        payment_id,
        min(created_at) as first_succeeded_at
    from withdrawal_notifications
    where payment_status = 'SUCCEEDED'
    group by 1
),

payment_first_failures as (
    select
        payment_id,
        min(created_at) as first_failed_at
    from withdrawal_notifications
    where notification_type = 'FAILURE'
    group by 1
)

select
    -- IDs
    p.payment_id,
    p.transaction_id,
    p.provider_ref,
    p.beneficiary_swift,
    p.intermediary_swift,
    p.method_id,
    p.method_uuid,
    p.paysend_global_id,
    p.jpm_ach_trace_id,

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
    p.uetr,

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
    -- Coalesce is needed for these timestamps as a bug made jpmorgan and coinbase payments
    -- to have no corresponding withdrawal notifications. This has been fixed on 2023-03-09.
    coalesce(pfs.first_succeeded_at, case when p.status = 'SUCCEEDED' then p.updated_at end) as first_succeeded_at,
    coalesce(pff.first_failed_at, case when p.status = 'FAILED' then p.updated_at end) as first_failed_at,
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
    left join payment_first_succeeds as pfs
        on p.payment_id = pfs.payment_id
    left join payment_first_failures as pff
        on p.payment_id = pff.payment_id
