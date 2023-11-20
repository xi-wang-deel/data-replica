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
    select
        withdrawal_id,
        automation_rule_id,
        transaction_id,
        external_transaction_id,
        account_number,
        withdrawal_method,
        client_method,
        payments_method_uuid,
        status,
        reference,
        payment_method,
        used_psp,
        purpose,
        approval_required_reason,
        type,
        city,
        state,
        post_code,
        country,
        currency,
        settlement_currency,
        settlement_amount,
        revenue,
        skip_fees,
        paid_at,
        created_at,
        updated_at,
        rates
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
    select
        transaction_id,
        profile_id,
        currency,
        amount,
        created_at
    from {{ ref('int_transactions') }}
),

payments as (
    select
        transaction_id,
        provider,
        account_type,
        payment_type,
        beneficiary_swift,
        payment_method_aba,
        is_wire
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

joined_decorated as (
    select
        w.*,
        -- IDs
        t.profile_id as withdrawer_profile_id,

        -- Strings
        p.provider as payment_provider,
        t.currency as transaction_currency,
        iff((w.used_psp = 'coinbase' or w.payment_method = 'coinbase'), w.currency, t.currency) as transaction_currency_with_crypto,
        iff(t.currency in ('USD', 'USDC'), 1, ifnull(w.rates['rates'][t.currency], c.fx_rate))::numeric(38, 8) as conversion_rate,
        {{ generate_custom_payment_method_name() }} as custom_payment_method,

        -- Numerics
        (t.amount * -1) as transaction_amount,
        round(abs(t.amount / conversion_rate), 2) as withdrawal_amount_usd,

        -- Timestamps
        fco.first_ever_failed_cancelled_at,
        fpa.first_ever_paid_at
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
),

-- net new withdrawals are the first paid withdrawal per partition block
net_new_per_withdrawer_id_provider as (
    select
        withdrawer_profile_id,
        payment_provider,
        min_by(withdrawal_id, created_at) as withdrawal_id
    from joined_decorated
    where status = 'paid'
    group by 1, 2
),

net_new_per_withdrawer_id_provider_currency as (
    select
        withdrawer_profile_id,
        payment_provider,
        currency,
        min_by(withdrawal_id, created_at) as withdrawal_id
    from joined_decorated
    where status = 'paid'
    group by 1, 2, 3
),

final as (
    select
        -- IDs
        j.withdrawal_id,
        j.automation_rule_id,
        j.transaction_id,
        j.external_transaction_id,
        j.withdrawer_profile_id,
        j.account_number,
        j.withdrawal_method,
        j.client_method,
        j.payments_method_uuid,

        -- Strings
        j.status,
        j.reference,
        j.payment_method,
        j.used_psp,
        j.purpose,
        j.approval_required_reason,
        j.type,
        j.city,
        j.state,
        j.post_code,
        j.country,
        j.currency,
        j.settlement_currency,
        j.payment_provider,
        j.transaction_currency,
        j.transaction_currency_with_crypto,
        j.conversion_rate,
        j.custom_payment_method,

        -- Numerics
        j.settlement_amount,
        j.revenue,
        j.transaction_amount,
        j.withdrawal_amount_usd,

        -- Booleans
        j.skip_fees,
        iff(nnwp.withdrawal_id is not null, true, false) as is_net_new_per_withdrawer_profile_id_payment_provider,
        iff(nnwpc.withdrawal_id is not null, true, false) as is_net_new_per_withdrawer_profile_id_payment_provider_currency,

        -- Dates

        -- Timestamps
        j.paid_at,
        j.created_at,
        j.updated_at,
        j.first_ever_failed_cancelled_at,
        j.first_ever_paid_at

        -- Semi-structured data
    from
        joined_decorated as j
        left join net_new_per_withdrawer_id_provider as nnwp
            on nnwp.withdrawal_id = j.withdrawal_id
        left join net_new_per_withdrawer_id_provider_currency as nnwpc
            on nnwpc.withdrawal_id = j.withdrawal_id
)

select *
from final
