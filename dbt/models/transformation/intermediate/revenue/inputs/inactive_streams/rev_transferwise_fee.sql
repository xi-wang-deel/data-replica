-- rev_transferwise_fee.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['do_not_run']
) }}
-- do_not_run tag in order to stop refreshing the model (last revenue on April'22), but still using it in fact_revenues_base

-- 30
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

fee_types as (
    select distinct
        start_date,
        end_date,
        bank_transfer_type,
        transfer_type
    from {{ ref('lkp_transferwise_currency_fees') }}
),

fees as (
    select
        tr.transaction_id,
        tr.created_at,
        tr.profile_id,
        tr.team_id,
        tr.invoice_id,
        tr.invoice_oid,
        w.paid_at,
        tr.currency,
        w.revenue,
        w.payload,
        w.payment_method,
        cf.bank_transfer_type,
        cf.transfer_type,
        abs(tr.amount) as amount,
        coalesce(w.rates['rates'][tr.currency], 1)::numeric(38, 8) as tr_rate,
        c.fx_rate_from_forex,
        iff(tr.currency not like 'USD%' and tr_rate = 1, c.fx_rate_from_forex, tr_rate) as fx_rate
    from
        {{ ref('int_transactions') }} as tr
        inner join fee_types as cf
            on
                tr.created_at >= cf.start_date
                and tr.created_at < cf.end_date
        left join {{ ref('stg_deel_public__withdrawal') }} as w
            on tr.transaction_id = w.transaction_id
        left join conversion as c
            on
                tr.currency = c.to_currency
                and w.paid_at::date = c.conversion_date
    where
        tr.transaction_type = 'pay_out'
        and w.status = 'paid'
        and (
            w.payment_method = 'transferwise'
            or (w.payment_method = 'bank_transfer' and w.payload['transferwise'] is not null)
        )
),

final as (
    select
        f.transaction_id,
        f.created_at,
        f.profile_id,
        f.team_id,
        f.invoice_id,
        f.invoice_oid,
        coalesce(f.paid_at, f.created_at) as paid_at,
        f.currency,
        f.revenue,
        cf.fee::numeric(38, 8) as fee,
        cf.flat_fee::numeric(38, 8) as flat_fee,
        f.payload,
        cf.transaction_currency,
        f.amount,
        f.fx_rate_from_forex,
        f.fx_rate,
        case
            when f.transfer_type like 'transferwise20201001%' and f.revenue is not null then f.revenue
            when f.currency = 'USD' and f.payload['currency'] = 'USD' and f.payload['type'] = 'swift_code' then 4.6
            when f.payment_method = 'bank_transfer' and cf.transaction_currency is not null
                then (cf.flat_fee::numeric(38, 8) + coalesce(abs(f.amount) * cf.fee::numeric(38, 8), 0))
            else 0
        end as rev_amount,
        case
            when f.transfer_type like 'transferwise20201001%' and f.revenue is not null then f.revenue
            when f.currency = 'USD' and f.payload['currency'] = 'USD' and f.payload['type'] = 'swift_code' then (4.6 / f.fx_rate)
            when f.payment_method = 'bank_transfer' and cf.transaction_currency is not null
                then (cf.flat_fee::numeric(38, 8) + coalesce(abs(f.amount) * cf.fee::numeric(38, 8), 0)) / f.fx_rate
            else 0
        end as amount_usd,
        iff(f.payment_method = 'bank_transfer', f.bank_transfer_type, f.transfer_type) as version
    from
        fees as f
        left join {{ ref('lkp_transferwise_currency_fees') }} as cf
            on
                f.payload['currency'] = cf.withdrawal_currency
                and f.currency = cf.transaction_currency
                and f.transfer_type = cf.transfer_type
)

select *
from final
