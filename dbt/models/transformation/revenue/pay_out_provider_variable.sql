{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
    select tr.id transaction_id, tr.created_at, w.paid_at, abs(tr.amount) amount, tr.currency, tr.user_id, c.team_id,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_wrate,
    p.fees['providerVariable']::numeric(38,8) providerVariable
  from {{ref('public_transactions')}} tr
  left join {{ref('public_contracts')}} c on c.id = tr.contract_id
  join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  join {{ref('payments_payment')}} p on p.client_ref = CAST(tr.id AS TEXT)
  where tr.transaction_type = 'pay_out'
    and w.status = 'paid'
    and w.paid_at is not null
)

select 26 as revenue_stream_id, transaction_id, created_at, paid_at, amount, currency, user_id, team_id, fx_wrate, round(providerVariable / fx_wrate ,2) as amount_usd
from v1
where providerVariable IS NOT NULL



/*
-- COMPARISON new VS old
with old as (
    select to_char(TRANSACTIONAT::date, 'YYYY-MM') transaction_date, type, sum(amount) amount_usd
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'payoutProviderVariable' and amount <> 0
    group by 1,2
), new as (
    select to_char(paid_at, 'YYYY-MM') paid_date, revenue_stream, sum(amount_usd) amount_usd
    from dev_transformation.dbt_revenue.pay_out_provider_variable
    where paid_at < '2021-08-01' and amount_usd <> 0
    group by 1,2
)
select new.paid_date, new.amount_usd, old.transaction_date, old.amount_usd, new.amount_usd - old.amount_usd as diff
from new
full outer join old on old.transaction_date = new.paid_date and old.type = new.revenue_stream
order by 1
;


-- TEST 1: different amounts
select old.INTERNALTRANSACTIONID, old.type, old.paidat, old.amount, new.paid_at, new.amount_usd, new.amount_usd - old.amount diff
from dev_transformation.dbt_revenue.pay_out_provider_variable new
join DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES old on old.INTERNALTRANSACTIONID = new.TRANSACTION_ID
where old.type = new.REVENUE_STREAM
and old.amount <> new.amount_usd;


-- TEST 2: are there any transactions that are in the new table and were not in the old one?
with old as (
    select *
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'payoutProviderVariable' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.pay_out_provider_variable
    where paid_at < '2021-08-01' and amount_usd <> 0
)
select new.transaction_id, to_char(new.created_at, 'YYYY-MM-DD') created_at, to_char(new.paid_at, 'YYYY-MM-DD') paid_at, new.user_id, new.currency, new.amount_usd
from new
left join old on old.internaltransactionid = new.transaction_id
where old.internaltransactionid is null
order by 2 asc;


-- TEST 3: are there any missing transactions in the new table
with old as (
    select *
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'payoutProviderVariable' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.pay_out_provider_variable
    where paid_at < '2021-08-01' and amount_usd <> 0
)

select distinct old.internaltransactionid as transactionid, to_char(old.transactionat::date, 'YYYY-MM-DD') transactionat, to_char(old.paidat::date,'YYYY-MM-DD') paidat, to_char(tr.deleted_at::date,'YYYY-MM-DD') transaction_deleted_date, old.amount, old.userid, wt.status withdrawal_status
from old
left join new on new.transaction_id = old.internaltransactionid
left join DEV_TRANSFORMATION.DBT_POSTGRES_RDS.PUBLIC_WITHDRAWAL wt on wt.internal_tx_id = old.internaltransactionid
left join raw.postgres_rds_public.transaction tr on tr.id = old.internaltransactionid
where new.transaction_id is null
and tr.deleted_at is not null;


 */