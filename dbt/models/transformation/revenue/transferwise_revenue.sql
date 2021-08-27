{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

 with v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, tr.currency, w.revenue, w.payload,
    abs(tr.amount) amount
  from {{ref('public_transactions')}} tr
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  where tr.created_at >= '2019-01-01' and tr.created_at < '2020-06-01'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['transferwise'] is not null
    and tr.currency <> w.payload['currency']::varchar
    and w.status = 'paid'
),
v2 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, tr.currency, w.revenue, w.payload,
    abs(tr.amount) amount
  from {{ref('public_transactions')}} tr
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  where tr.created_at >= '2020-06-01' and tr.created_at < '2020-10-01'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['transferwise'] is not null
    and tr.currency <> w.payload['currency']::varchar
    and w.status = 'paid'
),

v3 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, tr.currency, w.revenue, w.payload,
    abs(tr.amount) amount
  from {{ref('public_transactions')}} tr
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  where tr.created_at >= '2020-10-01' and tr.created_at < '2021-04-28'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['transferwise'] is not null
    and tr.currency <> w.payload['currency']::varchar
    and w.status = 'paid'
)

select 'transferwiseRevenue' as revenue_stream, transaction_id, user_id, paid_at, currency, amount,
       case when currency = 'USD' and ( payload['currency'] = 'GBP' OR payload['currency'] = 'EUR' )
            THEN coalesce(amount * 0.0065, 0) + floor(coalesce(amount, 0)/ 500) *1 + 1
            else floor(coalesce(amount, 0)/ 500) *1 + 1
            end as amount_usd, 'transferwise' as version
from v1
union all
select 'transferwiseRevenue' as revenue_stream, transaction_id, user_id, paid_at, currency, amount,
       case when currency = 'USD'and (payload['currency'] = 'GBP' OR payload['currency'] = 'EUR' )
            THEN coalesce(amount * 0.0065, 0) + floor(coalesce(amount, 0)/ 500) *1 + 1
            else floor(coalesce(amount, 0)/ 500) *1 + 1
            end as amount_usd, 'transferwise20201001' as version
from v2
union all
select 'transferwiseRevenue' as revenue_stream, transaction_id, user_id, paid_at, currency, amount,
       case when revenue is not null then 0
            when currency = 'USD'and (payload['currency'] = 'GBP' OR payload['currency'] = 'EUR' )
            THEN coalesce(amount * 0.0065, 0) + floor(coalesce(amount, 0)/ 500) *1 + 1
            else floor(coalesce(amount, 0)/ 500) *1 + 1
            end as amount_usd, 'transferwise20201001' as version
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