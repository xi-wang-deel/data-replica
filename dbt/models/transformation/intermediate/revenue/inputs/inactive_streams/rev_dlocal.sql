-- rev_dlocal.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['do_not_run']
) }}
-- do_not_run tag in order to stop refreshing the model (last revenue on April'22), but still using it in fact_revenues_base

-- TODO: #653 Do we want to use the forex table?
with conversions as ( -- noqa: disable=L039,L042,L048
    select t.* from (
        values
        ('USD', 'ARS',      0.0175, 3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'BRL',      0.021,  3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'CLP',      0.021,  3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'COP',      0.021,  3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'Ecuador',  0,      35, '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'MXN',      0.007,  3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'PEN',      0.0175, 3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'PYG',      0.021,  3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'UYU',      0.021,  3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('MXN', 'MXN',      0.007,  3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'BDT',      0.021,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'BOB',      0.021,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'BRL',      0.021,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'CLP',      0.021,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'COP',      0.021,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'Ecuador',  0,      25, '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'MXN',      0.007,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'PEN',      0.0175, 3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'PYG',      0.021,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'UYU',      0.021,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('MXN', 'MXN',      0.007,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'BDT',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'BOB',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'BRL',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'CLP',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'COP',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'CRC',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'CNY',      0.01,   2,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'EC',       0,      25, '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'MXN',      0.007,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'PEN',      0.0175, 3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'PYG',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'UYU',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('MXN', 'MXN',      0.007,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201')
    ) as t(source_currency, target_currency, fee, flat_fee, start_date, stop_date, version)
),
-- noqa: enable=all

versions as (
    select distinct
        start_date,
        stop_date,
        version
    from conversions
),


base as (
    select
        tr.transaction_id,
        tr.created_at,
        tr.profile_id,
        tr.invoice_id,
        tr.invoice_oid,
        tr.team_id,
        w.paid_at,
        tr.currency,
        w.revenue,
        c.fee::numeric(38, 8) as fee,
        c.flat_fee::numeric(38, 8) as flat_fee,
        abs(tr.amount) as amount,
        iff(w.rates['rates'][tr.currency] is null and tr.currency in ('USD', 'USDC'), 1, w.rates['rates'][tr.currency])::numeric(38, 8) as rate,
        w.rates['risks'][tr.currency]::numeric(38, 8) as fx_risks,
        w.rates['risk']::numeric(38, 8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as fx_rate,
        v.version
    from
        {{ ref('int_transactions') }} as tr
        inner join versions as v
            on
                tr.created_at >= v.start_date
                and tr.created_at < v.stop_date
        left join {{ ref('stg_deel_public__withdrawal') }} as w
            on tr.transaction_id = w.transaction_id
        left join conversions as c
            on
                w.payload['currency'] = c.target_currency
                and tr.currency = c.source_currency
                and v.version = c.version
    where
        tr.transaction_type = 'pay_out'
        and w.payment_method = 'bank_transfer'
        and w.payload['dlocal'] = 'true'
        and w.status = 'paid'
),

final as (
    select
        transaction_id,
        profile_id,
        invoice_id,
        invoice_oid,
        team_id,
        paid_at,
        created_at,
        currency,
        amount,
        fx_rate,
        fx_risks,
        fx_risk,
        iff(revenue is not null, revenue, amount * coalesce(fee, 0.021) + coalesce(flat_fee, 3)) as rev_amount, -- Note: Should the 3 in "ifnull(flat_fee, 3)" be a smaller number?
        rev_amount / fx_rate as amount_usd,
        version
    from base
)

select *
from final
