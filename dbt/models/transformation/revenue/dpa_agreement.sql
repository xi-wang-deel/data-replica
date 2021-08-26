{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select tr.id transaction_id, tr.created_at, inv.user_id, inv.id invoice_id, inv.paid_at, inv.payment_currency,
    abs(inv.amount)::integer amount
  from {{ref('public_transactions')}} tr
  join {{ref('public_invoices')}} inv on inv.internal_tx_id = tr.id
    where inv.status = 'paid'
    and tr.transaction_type = 'pay_in'
    and inv.payment_method is not null
    and inv.contract_id = -215
)

select 'dpaAgreement' as revenue_stream, transaction_id, created_at, payment_currency, user_id, amount as amount_usd
from v1



/*
TEST: New VS OLD data:
https://docs.google.com/spreadsheets/d/1Ij_ihFfm_-Oyl2I00nHV-DrBBz37AtXlkJbSAS_mceM/edit#gid=1666443392
NEW:
    select to_char(created_at, 'YYYY-MM'), sum(amount_usd)
    from dev_transformation.dbt_revenue.dpa_agreement
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'dpaAgreement'
    group by 1
    order by 1

Test 2:
select table1.transaction_id, table1.amount_usd
from dev_transformation.dbt_revenue.pay_in_provider_fixed table1
where table1.amount_usd not IN (0)
and table1.transaction_id NOT IN (SELECT table2.internaltransactionid FROM DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES table2)
order by 1
 */