{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- 16
with spread as (
  select 
      tr.transaction_id, 
      inv.invoice_id,
      tr.created_at, 
      tr.profile_id, 
      tr.team_id as team_id,  
      inv.paid_at, 
      inv.payment_currency as currency,
      inv.exchange_fee,
      abs(tr.amount) as amount,
      coalesce(inv.currency_rates['rates'][inv.payment_currency],1)::numeric(38,8) as fx_rate,
      inv.currency_rates['risks'][inv.payment_currency]::numeric(38,8) as fx_risks,
      inv.currency_rates['risk']::numeric(38,8) fx_risk,
      case 
          when inv.created_at < '2020-09-09' and ifNull(inv.exchange_fee, 0) = 0 and inv.currency != inv.payment_currency then 'v1'
          when inv.created_at >= '2020-08-17' and inv.exchange_fee > 0 then 'v2'  
      end as version,
      greatest(tr.dbt_valid_from, inv.dbt_valid_from) as valid_from,
      {{ stop_date([{'tr':true}, {'inv':true}]) }} as stop_date
  from 
      {{ ref('transactions_snapshot') }} tr
      join {{ ref('invoices_snapshot') }} inv 
          on inv.transaction_id = tr.transaction_id
          and {{ join_snapshots('inv', 'tr') }}
  where 
      inv.status = 'paid'
      and inv.root_invoice_id is null
)

select 
    transaction_id, 
    invoice_id,
    created_at, 
    profile_id, 
    team_id,  
    paid_at, 
    currency,
    exchange_fee,
    fx_rate,
    fx_risks,
    fx_risk,
    version,
    case version 
        when 'v1' then amount
        when 'v2' then exchange_fee
    end as amount,
    case version 
        when 'v1' then round(amount / fx_rate * (coalesce(fx_risks, fx_risk, 0)), 2) 
        when 'v2' then round(exchange_fee / fx_rate ,2)
    end as amount_usd,
    valid_from,
    stop_date
from spread
where version is not null


/*
-- COMPARISON new VS old
with old as (
    select to_char(TRANSACTIONAT::date, 'YYYY-MM') transaction_date, type, sum(amount) amount_usd
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'fxPayinSpread' and amount <> 0
    group by 1,2
), new as (
    select to_char(paid_at, 'YYYY-MM') paid_date, revenue_stream, sum(amount_usd) amount_usd
    from dev_transformation.dbt_revenue.fx_pay_in_spread
    where paid_at < '2021-08-01' and amount_usd <> 0
    group by 1,2
)
select new.paid_date, new.amount_usd, old.transaction_date, old.amount_usd, new.amount_usd - old.amount_usd as diff
from new
full outer join old on old.transaction_date = new.paid_date and old.type = new.revenue_stream
order by 1
;


-- TEST 1: different amounts
select old.INTERNALTRANSACTIONID, old.createdat, old.paidat, old.amount, new.paid_at, new.amount_usd, new.amount_usd - old.amount diff
from dev_transformation.dbt_revenue.fx_pay_in_spread new
join DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES old on old.INTERNALTRANSACTIONID = new.TRANSACTION_ID
where old.type = new.REVENUE_STREAM
and old.amount <> new.amount_usd;


-- TEST 2: are there any transactions that are in the new table and were not in the old one?
with old as (
    select *
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'fxPayinSpread' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.fx_pay_in_spread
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
    where transactionat < '2021-08-01' and type = 'fxPayinSpread' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.fx_pay_in_spread
    where paid_at < '2021-08-01' and amount_usd <> 0
)

select distinct old.internaltransactionid as transactionid, to_char(old.transactionat::date, 'YYYY-MM-DD') transactionat, to_char(old.paidat::date,'YYYY-MM-DD') paidat, to_char(tr.deleted_at::date,'YYYY-MM-DD') transaction_deleted_date, old.amount, old.userid
from old
left join new on new.transaction_id = old.internaltransactionid
left join raw.postgres_rds_public.transaction tr on tr.id = old.internaltransactionid
where new.transaction_id is null
and tr.deleted_at is not null;
 */