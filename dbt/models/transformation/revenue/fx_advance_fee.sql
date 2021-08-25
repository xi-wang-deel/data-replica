{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, r.created_at AS paid_at,
    abs(tr.amount)::float amount,
    coalesce(json_extract_path_text(r.rates, 'rates.'||tr.currency),1)::float fx_rate
  from {{ref('public_transactions')}} tr
  join {{ref('public_repayments')}} r on r.id = tr.repayment_id
  join {{ref('public_advances')}} a on a.id = r.advance_id
    where tr.contract_id = -206
    and tr.transaction_type = 'pay_out'
)

select 'fxAdvanceFee' as revenue_stream, transaction_id, created_at, amount, user_id, paid_at, (amount/fx_rate) * 0.006 as amount_usd
from v1


/*
TEST: New VS OLD data:
https://docs.google.com/spreadsheets/d/1Ij_ihFfm_-Oyl2I00nHV-DrBBz37AtXlkJbSAS_mceM/edit#gid=1666443392
NEW:
    select to_char(paid_at, 'YYYY-MM'), sum(amount_usd)
    from dev_transformation.dbt_revenue.fx_advance_fee
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'fxAdvanceFee'
    group by 1
    order by 1

Test 2:
select table1.transaction_id, table1.amount_usd
from dev_transformation.dbt_revenue.fx_Deel_Cards table1
where table1.amount_usd not IN (0)
and table1.transaction_id NOT IN (SELECT table2.internaltransactionid FROM DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES table2)
order by 1
 */