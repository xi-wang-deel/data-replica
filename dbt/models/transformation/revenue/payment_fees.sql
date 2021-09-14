{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, inv.team_id, inv.id invoice_id, inv.paid_at, inv.payment_currency as currency,
    abs(inv.fee) amount,
    coalesce(inv.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  join {{ref('public_invoices')}} inv on inv.internal_tx_id = tr.id
    where inv.status = 'paid'
    and tr.created_at >= '2000-01-01' and tr.created_at <= '2021-04-22'
    and tr.transaction_type = 'pay_in'
    and inv.root_invoice_id is null
    and inv.payment_method is not null
)

select 20 as revenue_stream_id,
       transaction_id,
       created_at,
       paid_at,
       amount,
       currency,
       user_id,
       team_id,
       fx_rate,
       round(amount / fx_rate ,2) as amount_usd
from v1


/*
TEST: New VS OLD data:
https://docs.google.com/spreadsheets/d/1Ij_ihFfm_-Oyl2I00nHV-DrBBz37AtXlkJbSAS_mceM/edit#gid=1666443392
NEW:
    select to_char(created_at, 'YYYY-MM'), sum(amount_usd)
    from dev_transformation.dbt_revenue.payment_fees
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'paymentFees'
    group by 1
    order by 1

Test 2:
select table1.transaction_id, table1.amount_usd
from dev_transformation.dbt_revenue.pay_in_provider_fixed table1
where table1.amount_usd not IN (0)
and table1.transaction_id NOT IN (SELECT table2.internaltransactionid FROM DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES table2)
order by 1
 */