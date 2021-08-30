{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

select 1
/*  commented due to errors

    ,
    tags = ["revenue"]

with v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, w.paid_at, tr.currency, trw.fee,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][trw.source_currency],1)::numeric(38,8) fx_rate
  from {{ref('public_transactions')}} tr
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  inner join {{ref('transferwise_data')}} trw on w.tx_id = trw.id::varchar
    where w.status = 'paid'
    and tr.created_at >= '2000-10-01' and tr.created_at <= '2021-04-28'
    and tr.transaction_type = 'pay_out'
    and w.payment_method::varchar = 'bank_transfer'
    and w.payload['transferwise'] is not null
)

select 'transferwiseReal' as revenue_stream, transaction_id, created_at, amount, currency, user_id, paid_at, fx_rate, (fee / fx_rate)::float as amount_usd
from v1
 */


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