{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, w.revenue, tr.currency,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate,
    w.rates['risks'][tr.currency]::numeric(38,8) fx_risks,
    w.rates['risk']::numeric(38,8) fx_risk
  from {{ref('public_transactions')}} tr
  join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  where tr.created_at  >= '1970-01-01' and tr.created_at  <= '2021-04-16T15:19:00Z'
    and tr.transaction_type = 'pay_out'
    and w.status = 'paid'
    and w.payment_method = 'pay_pal'
)

select 'paypal' as revenue_stream, transaction_id, created_at, user_id, paid_at,
       currency, amount, fx_rate, fx_risks, fx_risk,
       round(
       CASE
           WHEN revenue IS NOT NULL THEN revenue
           ELSE amount / fx_rate * ( 1 + coalesce(fx_risks, fx_risk, 0))* 0.025
       END,2) as amount_usd
from v1





/*
TEST: New VS OLD data:
https://docs.google.com/spreadsheets/d/1Ij_ihFfm_-Oyl2I00nHV-DrBBz37AtXlkJbSAS_mceM/edit#gid=1666443392
NEW:
    select to_char(created_at, 'YYYY-MM'), sum(amount_usd)
    from dev_transformation.dbt_revenue.paypal
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'paypal'
    group by 1
    order by 1

select table1.transaction_id, table1.amount_usd
    from dev_transformation.dbt_revenue.fx_pay_in_spread table1
    where table1.amount_usd not IN (0)
    and table1.transaction_id NOT IN
                                     (SELECT table2.internaltransactionid FROM DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES table2)
    order by 1
 */