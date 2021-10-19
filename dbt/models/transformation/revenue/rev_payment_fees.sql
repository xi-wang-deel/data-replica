{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- 20
select 
    tr.transaction_id, 
    tr.created_at, 
    tr.profile_id, 
    tr.team_id, 
    inv.invoice_id, 
    inv.paid_at, 
    inv.payment_currency as currency,
    abs(inv.fee) as amount,
    ifNull(inv.currency_rates['rates'][tr.currency], 1)::numeric(38, 8) as fx_rate,
    round(abs(inv.fee) / ifNull(inv.currency_rates['rates'][tr.currency], 1)::numeric(38, 8), 2) as amount_usd,
    greatest(tr.dbt_valid_from, inv.dbt_valid_from) as valid_from,
    {{ stop_date([{'tr':true}, {'inv':true}]) }} as stop_date
from 
    {{ ref('transactions_snapshot') }} tr
    join {{ ref('invoices_snapshot') }} inv 
        on inv.transaction_id = tr.transaction_id
        and {{ join_snapshots('inv', 'tr') }}
where 
      inv.status = 'paid'
      and tr.transaction_type = 'pay_in'
      and tr.created_at between '2000-01-01' and '2021-04-22'
      and inv.root_invoice_id is null
      and inv.payment_method is not null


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