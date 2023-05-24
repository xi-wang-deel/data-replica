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
    from {{ ref('stg_transactions') }}
),

payments as (
    select *
    from {{ ref('stg_deel_payments__payment') }}
),

first_cancelled_or_failed_updated_at as (
    select
        id as withdrawal_id,
        min(updated_at) as first_ever_failed_cancelled_at
    from {{ ref('deel_public__withdrawal_snapshot') }}
    where status in ('cancelled', 'failed')
    group by 1
),

first_paid_at as (
    select
        id as withdrawal_id,
        min(paid_at) as first_ever_paid_at
    from {{ ref('deel_public__withdrawal_snapshot') }}
    where status = 'paid'
    group by 1
)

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
    t.transaction_currency,
    iff((w.used_psp = 'coinbase' or w.payment_method = 'coinbase'), w.currency, t.transaction_currency) as transaction_currency_with_crypto,
    iff(t.transaction_currency in ('USD', 'USDC'), 1, ifnull(w.rates['rates'][t.transaction_currency], c.fx_rate))::numeric(38, 8) as conversion_rate,
    case
        -- e-wallet bank transfer
        when w.payment_method = 'bank_transfer'
                and p.provider = 'dlocal'
                and len(p.account_type) > 1
            then 'E-wallet Bank Transfer'
        when w.payment_method = 'bank_transfer'
                and p.provider = 'wise'
                and w.type in ('philippinesmobile', 'kenya_mobile', 'russiarapida', 'ghana_mobile', 'singapore_paynow',
                                'hong_kong_fps', 'malaysian_duitnow', 'indian_upi', 'indonesianmobile', 'australian_bpay')
            then 'E-wallet Bank Transfer'
        -- bank transfer slicing
        when w.payment_method = 'bank_transfer'
                and p.provider = 'jpmorgan'
                and (p.is_wire or p.payment_type = 'swift_code' or p.data like '%bic%')
            then 'SWIFT Bank Transfer'
        when w.payment_method = 'bank_transfer'
                and p.provider = 'jpmorgan'
                and (not p.is_wire or p.payment_type = 'aba' or p.payment_method_aba is not null)
            then 'Local Bank Transfer'
        when w.payment_method = 'bank_transfer'
                and p.provider = 'wise'
                and (w.type is null or w.type not in ('philippinesmobile', 'kenya_mobile', 'russiarapida', 'ghana_mobile', 'singapore_paynow',
                                                    'hong_kong_fps', 'malaysian_duitnow', 'indian_upi', 'indonesianmobile', 'australian_bpay'))
            then 'Local Bank Transfer'
        when w.payment_method = 'bank_transfer'
                and p.provider = 'dlocal'
                and (p.account_type is null or len(p.account_type) = 1)
            then 'Local Bank Transfer'
        when w.payment_method = 'bank_transfer' and p.provider = 'revolut' then 'Local Bank Transfer'
        when w.payment_method = 'bank_transfer' and p.provider = 'bts' then 'Local Bank Transfer'
        when w.payment_method = 'bank_transfer' and p.provider = 'payoneer' then 'Local Bank Transfer'
        when w.payment_method = 'bank_transfer' and p.provider = 'paysend' then 'Local Bank Transfer'
        -- wallet transfers
        when w.payment_method in ('transferwise', 'revolut', 'payoneer', 'pay_pal') then 'Wallet Transfer'
        -- crypto transfers
        when w.payment_method in ('binance', 'coinbase') then 'Crypto Transfer'
        -- instant card transfers
        when w.payment_method = 'instant_card_transfer' then 'Instant Card Transfer'
        else w.payment_method
    end as payment_method_option,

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
        on c.to_currency = t.transaction_currency
        and c.conversion_date = t.created_at::date
    left join first_cancelled_or_failed_updated_at as fco
        on fco.withdrawal_id = w.withdrawal_id
    left join first_paid_at as fpa
        on fpa.withdrawal_id = w.withdrawal_id
    left join payments as p
        on w.transaction_id = p.transaction_id
where {{ filter_out_test_data(profile_id_field = 't.profile_id') }}



