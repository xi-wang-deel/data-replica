{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- TODO move 0.006 do a separate table with historical values
-- 12
select 
    tr.transaction_id, 
    tr.invoice_id, 
    tr.profile_id,
    tr.team_id,
    tr.created_at,
    tr.currency,
    abs(tr.amount)::float amount,
    coalesce(r.currency_rates['rates'][tr.currency],1)::numeric(38,8) fx_rate,
    round((abs(tr.amount)::float / coalesce(r.currency_rates['rates'][tr.currency],1)::numeric(38,8)) * 0.006,2) as amount_usd,
    greatest(tr.dbt_valid_from, r.dbt_valid_from, a.dbt_valid_from) as valid_from,
    {{ stop_date([{'tr':true}, {'r':true}, {'a':false}]) }} as stop_date
from 
    {{ ref('transactions_snapshot') }} tr
    join {{ ref('repayments_snapshot') }} r 
        on r.repayment_id = tr.repayment_id
        and {{ join_snapshots('r', 'tr') }}
    join {{ ref('advances_snapshot') }} a 
        on a.advance_id = r.advance_id
        and {{ join_snapshots('a', 'r') }}
where 
    tr.contract_id = -206
    and tr.transaction_type = 'pay_out'


/*
-- COMPARISON new VS old
with old as (
    select to_char(TRANSACTIONAT::date, 'YYYY-MM') transaction_date, type, sum(amount) amount_usd
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'fxAdvanceFee' and amount <> 0
    group by 1,2
), new as (
    select to_char(paid_at, 'YYYY-MM') paid_date, revenue_stream, sum(amount_usd) amount_usd
    from dev_transformation.dbt_revenue.fx_advance_fee
    where paid_at < '2021-08-01' and amount_usd <> 0
    group by 1,2
)
select new.paid_date, new.amount_usd, old.transaction_date, old.amount_usd, new.amount_usd - old.amount_usd as diff
from new
full outer join old on old.transaction_date = new.paid_date and old.type = new.revenue_stream
order by 1
;


-- TEST 1: different amounts
select old.INTERNALTRANSACTIONID, old.createdat, old.paidat, old.amount old_amount, new.paid_at, new.amount_usd new_amount, new.amount_usd - old.amount diff
from dev_transformation.dbt_revenue.fx_advance_fee new
join DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES old on old.INTERNALTRANSACTIONID = new.TRANSACTION_ID
where old.type = new.REVENUE_STREAM
and old.amount <> new.amount_usd;


-- TEST 2: are there any transactions that are in the new table and were not in the old one?
with old as (
    select *
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'fxAdvanceFee' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.fx_advance_fee
    where paid_at < '2021-08-01' and amount_usd <> 0
)
select new.transaction_id, to_char(new.paid_at, 'YYYY-MM-DD') paid_at, new.user_id, new.amount_usd
from new
left join old on old.internaltransactionid = new.transaction_id
where old.internaltransactionid is null
order by 2 asc;


-- TEST 3: are there any missing transactions in the new table
with old as (
    select *
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'fxAdvanceFee' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.fx_advance_fee
    where paid_at < '2021-08-01' and amount_usd <> 0
)

select distinct old.internaltransactionid as transactionid, to_char(old.transactionat::date, 'YYYY-MM-DD') transactionat, to_char(old.paidat::date,'YYYY-MM-DD') paidat, to_char(tr.deleted_at::date,'YYYY-MM-DD') transaction_deleted_date, old.amount, old.userid
from old
left join new on new.transaction_id = old.internaltransactionid
left join raw.postgres_rds_public.transaction tr on tr.id = old.internaltransactionid
where new.transaction_id is null
and tr.deleted_at is not null;
 */