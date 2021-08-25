{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select t.id internal_transaction_id, t.timestamp as transaction_at, t.timestamp as paid_at, t.UserId,
    abs(t.accountAmount)::float amount
  from {{ref('cards_transactions')}} t
  join {{ref('cards_users')}} u on u.id = t.UserId
    where t.type IN ('DEPOSIT', 'WITHDRAWAL')
    and t.transactionCurrency <> 'USD'
    and t.status = 'APPROVED'
    and u.ServiceId = 4
)

select 'fxDeelCards' as revenue_stream, internal_transaction_id, transaction_at, amount, UserId, paid_at, (amount/0.994) * 0.006 as amount_usd
from v1


/*
TEST: New VS OLD data:
https://docs.google.com/spreadsheets/d/1Ij_ihFfm_-Oyl2I00nHV-DrBBz37AtXlkJbSAS_mceM/edit#gid=1666443392
NEW:
    select to_char(paid_at, 'YYYY-MM'), sum(amount_usd)
    from dev_transformation.dbt_revenue.fx_Deel_Cards
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'fxDeelCards'
    group by 1
    order by 1

Test 2:
select table1.transaction_id, table1.amount_usd
from dev_transformation.dbt_revenue.fx_Deel_Cards table1
where table1.amount_usd not IN (0)
and table1.transaction_id NOT IN (SELECT table2.internaltransactionid FROM DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES table2)
order by 1
 */