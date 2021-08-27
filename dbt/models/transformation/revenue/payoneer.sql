{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, w.revenue,
    abs(tr.amount) amount,
    coalesce(json_extract_path_text(w.rates, 'rates.'||tr.currency)::float,1)::float fx_rate,
    json_extract_path_text(w.rates, 'risks.'||tr.currency)::float fx_risks,
    json_extract_path_text(w.rates, 'risk')::float fx_risk
  from {{ref('public_transactions')}} tr
  join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  where tr.created_at  >= '1970-01-01' and tr.created_at  <= '2021-04-16'
    and tr.transaction_type = 'pay_out'
    and w.status = 'paid'
    and w.payment_method = 'payoneer'
)

select 'payoneer' as revenue_stream, transaction_id, created_at, user_id, paid_at, amount, fx_rate,
       CASE WHEN revenue IS NOT NULL THEN revenue
       ELSE GREATEST(amount / fx_rate * ( 1 + coalesce(fx_risks, fx_risk, 0))* 0.01,12) END as amount_usd
from v1





/*
TEST: New VS OLD data:
https://docs.google.com/spreadsheets/d/1Ij_ihFfm_-Oyl2I00nHV-DrBBz37AtXlkJbSAS_mceM/edit#gid=1666443392
NEW:
    select to_char(created_at, 'YYYY-MM'), sum(amount_usd)
    from dev_transformation.dbt_revenue.payoneer
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'payoneer'
    group by 1
    order by 1

select table1.transaction_id, table1.amount_usd
    from dev_transformation.dbt_revenue.fx_pay_in_spread table1
    where table1.amount_usd not IN (0)
    and table1.transaction_id NOT IN
                                     (SELECT table2.internaltransactionid FROM DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES table2)
    order by 1
 */