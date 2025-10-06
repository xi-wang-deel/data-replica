-- fact_withdrawals.sql

{{
  config(
    materialized = 'table',
    unique_key = 'withdrawal_id',
    schema = 'fintech',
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
        profile_id as withdrawer_profile_id,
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
        beneficiary_name,
        ict_card_brand,
        settlement_amount,
        revenue,
        skip_fees,
        paid_at,
        created_at,
        updated_at,
        _fivetran_synced,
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
    from {{ ref('stg_deel_public__transactions') }}
    where deleted_at is null
),

payments as (
    select
        transaction_id,
        payment_id,
        provider,
        account_type,
        payment_type,
        beneficiary_swift,
        payment_method_aba,
        is_wire,
        method_uuid
    from {{ ref('int_payments_payment') }}
    where
        is_treasury_transfer_payment = false
        and is_payment_request_part_payment = false
),

payments_fintech as (
    select
        transaction_id,
        first_succeeded_at,
        last_succeeded_at,
        first_eta_at,
        last_eta_at
    from {{ ref('int_payments') }}
),

delayed_withdrawals as (
    select distinct payment_id
    from {{ ref('fact_withdrawal_notifications') }}
    where notification_type = 'PROVIDER_DELAY'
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

last_payin_to_contractor as (
    select
        child_invoices.organization_id,
        withdrawals.withdrawal_id
    from withdrawals
        left join payments
            on payments.transaction_id = withdrawals.transaction_id
        left join {{ ref('int_payments_method') }} as payments_method --to obtain the withdrawer profile_id for cancelled withdrawals
            on payments.method_uuid = payments_method.payment_method_uuid
        left join {{ ref('int_child_invoices') }} as child_invoices
            on
                payments_method.profile_id = child_invoices.contractor_profile_id
                and withdrawals.created_at >= child_invoices.paid_at --only consider invoices paid before the withdrawal creation
    where
        child_invoices.status = 'paid'
        and child_invoices.type = 'PAYMENT'
        and not child_invoices.is_parent_invoice
        and withdrawals.purpose != 'client_refund' --only for contractor withdrawals
    qualify row_number() over (partition by withdrawals.withdrawal_id order by datediff('millisecond', child_invoices.paid_at, withdrawals.created_at) asc) = 1 --only keep the last paid invoice before the withdrawal creation
),

joined_decorated as (
    select
        w.*,
        -- IDs
        lpc.organization_id as last_payin_organization_id,

        -- Strings
        p.provider as payment_provider,
        t.currency as transaction_currency,
        iff((w.used_psp = 'coinbase' or w.payment_method = 'coinbase'), w.currency, t.currency) as transaction_currency_with_crypto,
        iff(t.currency in ('USD', 'USDC'), 1, coalesce(w.rates['rates'][t.currency], c.fx_rate))::numeric(38, 8) as conversion_rate,
        {{ generate_custom_payment_method_name() }} as custom_payment_method,

        -- Numerics
        (t.amount * -1) as transaction_amount,
        round(abs(t.amount / conversion_rate), 2) as withdrawal_amount_usd,

        --Booleans
        dw.payment_id is not null as is_delayed,

        -- Timestamps
        fco.first_ever_failed_cancelled_at,
        fpa.first_ever_paid_at,
        pf.first_succeeded_at,
        pf.last_succeeded_at,
        pf.first_eta_at,
        pf.last_eta_at

    from
        withdrawals as w
        left join transactions as t
            on w.transaction_id = t.transaction_id
        left join conversion as c
            on
                t.currency = c.to_currency
                and t.created_at::date = c.conversion_date
        left join first_cancelled_or_failed_updated_at as fco
            on w.withdrawal_id = fco.withdrawal_id
        left join first_paid_at as fpa
            on w.withdrawal_id = fpa.withdrawal_id
        left join payments as p
            on w.transaction_id = p.transaction_id
        left join payments_fintech as pf
            on w.transaction_id = pf.transaction_id
        left join delayed_withdrawals as dw
            on p.payment_id = dw.payment_id
        left join last_payin_to_contractor as lpc
            on w.withdrawal_id = lpc.withdrawal_id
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
        j.last_payin_organization_id,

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
        j.beneficiary_name,
        j.ict_card_brand,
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
        j.is_delayed,

        -- Dates

        -- Timestamps
        j.paid_at,
        j.created_at,
        j.updated_at,
        j.first_ever_failed_cancelled_at,
        j.first_ever_paid_at,
        j.first_eta_at,
        j.last_eta_at,
        j.first_succeeded_at,
        j.last_succeeded_at,
        j._fivetran_synced

        -- Semi-structured data
    from
        joined_decorated as j
        left join net_new_per_withdrawer_id_provider as nnwp
            on j.withdrawal_id = nnwp.withdrawal_id
        left join net_new_per_withdrawer_id_provider_currency as nnwpc
            on j.withdrawal_id = nnwpc.withdrawal_id
)

select *
from final
