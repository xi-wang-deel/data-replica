{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, inv.team_id, inv.id invoice_id, inv.paid_at, tr.currency,
    abs(tr.amount)::numeric(38,8) amount,
    coalesce(inv.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate,
    inv.rates['risks'][tr.currency]::numeric(38,8) fx_risks,
    inv.rates['risk']::numeric(38,8) fx_risk
  from {{ref('public_transactions')}} tr
  join {{ref('public_invoices')}} inv on inv.id = tr.item_id_int
    where tr.contract_id = -204
    and tr.transaction_type = 'pay_out'
)

select 8 as revenue_stream_id, transaction_id, invoice_id, created_at, paid_at, amount, currency, user_id, team_id, fx_rate, fx_risks, fx_risk,
       round(amount / fx_rate  * ( 1 + coalesce(fx_risks, fx_risk, 0)),2)  as amount_usd
from v1


/*
-- COMPARISON new VS old
with old as (
    select to_char(TRANSACTIONAT::date, 'YYYY-MM') transaction_date, type, sum(amount) amount_usd
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'earlyPayout' and amount <> 0
    group by 1,2
), new as (
    select to_char(created_at, 'YYYY-MM') created_at, revenue_stream, sum(amount_usd) amount_usd
    from dev_transformation.dbt_revenue.early_pay_out
    where created_at < '2021-08-01' and amount_usd <> 0
    group by 1,2
)
select new.created_at, new.amount_usd, old.transaction_date, old.amount_usd, new.amount_usd - old.amount_usd as diff
from new
full outer join old on old.transaction_date = new.created_at and old.type = new.revenue_stream
order by 1
;


-- TEST 1: different amounts
select old.INTERNALTRANSACTIONID, old.createdat, old.paidat, old.amount old_amount, new.paid_at, new.amount_usd new_amount, new.amount_usd - old.amount diff
from dev_transformation.dbt_revenue.early_pay_out new
join DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES old on old.INTERNALTRANSACTIONID = new.transaction_id
where old.type = new.REVENUE_STREAM
and old.amount <> new.amount_usd;


-- TEST 2: are there any transactions that are in the new table and were not in the old one?
with old as (
    select *
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'earlyPayout' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.early_pay_out
    where created_at < '2021-08-01' and amount_usd <> 0
)
select new.transaction_id, to_char(new.created_at, 'YYYY-MM-DD') created_at, new.user_id, new.amount_usd
from new
left join old on old.internaltransactionid = new.transaction_id
where old.internaltransactionid is null
order by 2 asc;


-- TEST 3: are there any missing transactions in the new table
with old as (
    select *
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'earlyPayout' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.early_pay_out
    where created_at < '2021-08-01' and amount_usd <> 0
)

select distinct old.internaltransactionid as transactionid, to_char(old.transactionat::date, 'YYYY-MM-DD') transactionat, to_char(old.paidat::date,'YYYY-MM-DD') paidat, to_char(tr.deleted_at::date,'YYYY-MM-DD') transaction_deleted_date, old.amount, old.userid
from old
left join new on new.transaction_id = old.internaltransactionid
left join raw.postgres_rds_public.transaction tr on tr.id = old.internaltransactionid
where new.transaction_id is null
and tr.deleted_at is not null;
 */