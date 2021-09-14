{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, c.team_id, w.paid_at, tr.currency,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  left join {{ref('public_contracts')}} c on c.id = tr.contract_id
  join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
    where w.status = 'paid'
    and tr.created_at >= '2000-01-01' and tr.created_at <= '2021-04-20'
    and tr.transaction_type = 'pay_out'
    and w.payment_method::varchar = 'coinbase'
)

select 15 as revenue_stream_id, transaction_id, created_at, amount, currency, user_id, team_id, paid_at, fx_rate, round(round(amount / fx_rate ,1) *0.02,2) as amount_usd
from v1


/*
TEST: New VS OLD data:
https://docs.google.com/spreadsheets/d/1Ij_ihFfm_-Oyl2I00nHV-DrBBz37AtXlkJbSAS_mceM/edit#gid=1666443392
NEW:
    select to_char(created_at, 'YYYY-MM'), sum(amount_usd)
    from dev_transformation.dbt_revenue.fx_deel_crypto
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'fxDeelCrypto'
    group by 1
    order by 1

Test 2:
select table1.transaction_id, table1.amount_usd
from dev_transformation.dbt_revenue.pay_in_provider_fixed table1
where table1.amount_usd not IN (0)
and table1.transaction_id NOT IN (SELECT table2.internaltransactionid FROM DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES table2)
order by 1
 */