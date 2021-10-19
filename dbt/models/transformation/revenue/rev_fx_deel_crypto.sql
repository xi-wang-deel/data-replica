{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- 15
select 
    tr.transaction_id, 
    tr.created_at, 
    tr.profile_id,
    tr.invoice_id,
    tr.team_id,
    w.paid_at, 
    tr.currency,
    abs(tr.amount) as amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate,
    round(round(abs(tr.amount) / coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) ,1) * 0.02, 2) as amount_usd,
    greatest(tr.dbt_valid_from, w.dbt_valid_from) as valid_from,
    {{ stop_date([{'tr':true}, {'w':false}]) }} as stop_date
from 
    {{ ref('transactions_snapshot') }} tr
    join {{ ref('withdrawal_snapshot') }} w 
        on w.transaction_id = tr.transaction_id
        and {{ join_snapshots('tr', 'w') }}
where 
    w.status = 'paid'
    and tr.created_at between '2000-01-01' and '2021-04-20'
    and tr.transaction_type = 'pay_out'
    and w.payment_method::varchar = 'coinbase'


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