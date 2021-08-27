{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with conversion1 as (
                    select t.* from (values
                        ('USD', 'ARS', 0.0175, 3),
                        ('USD', 'BRL', 0.021, 3),
                        ('USD', 'CLP', 0.021, 3),
                        ('USD', 'COP', 0.021, 3),
                        ('USD', 'Ecuador', 0, 35),
                        ('USD', 'MXN', 0.007, 3),
                        ('USD', 'PEN', 0.0175, 3),
                        ('USD', 'PYG', 0.021, 3),
                        ('USD', 'UYU', 0.021, 3),
                        ('MXN', 'MXN', 0.007, 3)
                    ) as t(sourceCurrency, targetCurrency, fee, flatFee)),

conversion2 as (
                    select t.* from (values
                        ('USD', 'BDT', 0.021, 3),
                        ('USD', 'BOB', 0.021, 3),
                        ('USD', 'BRL', 0.021, 3),
                        ('USD', 'CLP', 0.021, 3),
                        ('USD', 'COP', 0.021, 3),
                        ('USD', 'Ecuador', 0, 25),
                        ('USD', 'MXN', 0.007, 3),
                        ('USD', 'PEN', 0.0175, 3),
                        ('USD', 'PYG', 0.021, 3),
                        ('USD', 'UYU', 0.021, 3),
                        ('MXN', 'MXN', 0.007, 3)
                    ) as t(sourceCurrency, targetCurrency, fee, flatFee)),

conversion3 as (
                    select t.* from (values
                        ('USD', 'BDT', 0.021, 3),
                        ('USD', 'BOB', 0.021, 3),
                        ('USD', 'BRL', 0.021, 3),
                        ('USD', 'CLP', 0.021, 3),
                        ('USD', 'COP', 0.021, 3),
                        ('USD', 'CRC', 0.021, 3),
                        ('USD', 'CNY', 0.01, 2),
                        ('USD', 'EC', 0, 25),
                        ('USD', 'MXN', 0.007, 3),
                        ('USD', 'PEN', 0.0175, 3),
                        ('USD', 'PYG', 0.021, 3),
                        ('USD', 'UYU', 0.021, 3),
                        ('MXN', 'MXN', 0.007, 3)
                    ) as t(sourceCurrency, targetCurrency, fee, flatFee)),

 v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, tr.currency, w.revenue, c.fee, c.flatFee,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate,
    w.rates['risks'][tr.currency]::numeric(38,8) fx_risks,
    w.rates['risk']::numeric(38,8) fx_risk
  from {{ref('public_transactions')}} tr
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  left join conversion1 c on w.payload['currency'] = c.targetCurrency and tr.currency = c.sourceCurrency
  where tr.created_at >= '2019-01-01' and tr.created_at < '2020-10-14'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['dlocal'] = 'true'
    and w.status = 'paid'
),
v2 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, tr.currency, w.revenue, c.fee, c.flatFee,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate,
    w.rates['risks'][tr.currency]::numeric(38,8) fx_risks,
    w.rates['risk']::numeric(38,8) fx_risk
  from {{ref('public_transactions')}} tr
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  left join conversion2 c on w.payload['currency'] = c.targetCurrency and tr.currency = c.sourceCurrency
  where tr.created_at >= '2020-10-14' and tr.created_at < '2021-01-31'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['dlocal'] = 'true'
    and w.status = 'paid'
),
v3 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, tr.currency, w.revenue, c.fee, c.flatFee,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate,
    w.rates['risks'][tr.currency]::numeric(38,8) fx_risks,
    w.rates['risk']::numeric(38,8) fx_risk
  from {{ref('public_transactions')}} tr
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  left join conversion3 c on w.payload['currency'] = c.targetCurrency and tr.currency = c.sourceCurrency
  where tr.created_at >= '2021-02-01' and tr.created_at < '2021-04-16'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['dlocal'] = 'true'
    and w.status = 'paid'
)

select 'dlocal' as revenue_stream, transaction_id, user_id, paid_at, currency, amount, fx_rate, fx_risks, fx_risk,
       case when revenue IS NOT NULL THEN revenue
            else (round(amount / fx_rate * (1 + coalesce(fx_risks, fx_risk, 0)),2) * coalesce(fee,0.021) +coalesce(flatFee,3))
            end as amount_usd, 'dlocal1' as version
from v1
union all
select 'dlocal' as revenue_stream, transaction_id, user_id, paid_at, currency, amount, fx_rate, fx_risks, fx_risk,
       case when revenue IS NOT NULL THEN revenue
            else (round(amount / fx_rate * (1 + coalesce(fx_risks, fx_risk, 0)),2) * coalesce(fee,0.021) +coalesce(flatFee,3))
            end as amount_usd, 'dlocal20201014' as version
from v2
union all
select 'dlocal' as revenue_stream, transaction_id, user_id, paid_at, currency, amount, fx_rate, fx_risks, fx_risk,
       case when revenue IS NOT NULL THEN revenue
            else (round(amount / fx_rate * (1 + coalesce(fx_risks, fx_risk, 0)),2) * coalesce(fee,0.021) +coalesce(flatFee,3))
            end as amount_usd, 'dlocal20210201' as version
from v3


/*
TEST: New VS OLD data: https://docs.google.com/spreadsheets/d/1VSyZBZ6AHQBI5OYT2RpkSY3G3CyV1RfNC1-aQYzf448/edit#gid=0
NEW:
    select to_char(PAID_AT, 'YYYY-MM'), sum(amount_usd)
    from analytics.dbt_revenue.fact_revenues
    where revenue_stream = 'saasFees'
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'saasFees'
    group by 1
    order by 1
 */