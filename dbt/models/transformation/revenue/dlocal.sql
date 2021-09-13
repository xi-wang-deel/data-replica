{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with conversion1 as (
                    select t.* from (values
                        ('USD', 'ARS', 0.0175, 3),
                        ('USD', 'BRL', 0.021, 3),
                        ('USD', 'CLP', 0.021, 3),
                        ('USD', 'COP', 0.021, 3),
                        ('USD', 'Ecuador', 0, 35),
                        ('USD', 'MXN', 0.007, 3),
                        ('USD', 'PEN', 0.0175, 3),
                        ('USD', 'PYG', 0.021, 3),
                        ('USD', 'UYU', 0.021, 3),
                        ('MXN', 'MXN', 0.007, 3)
                    ) as t(sourceCurrency, targetCurrency, fee, flatFee)),

conversion2 as (
                    select t.* from (values
                        ('USD', 'BDT', 0.021, 3),
                        ('USD', 'BOB', 0.021, 3),
                        ('USD', 'BRL', 0.021, 3),
                        ('USD', 'CLP', 0.021, 3),
                        ('USD', 'COP', 0.021, 3),
                        ('USD', 'Ecuador', 0, 25),
                        ('USD', 'MXN', 0.007, 3),
                        ('USD', 'PEN', 0.0175, 3),
                        ('USD', 'PYG', 0.021, 3),
                        ('USD', 'UYU', 0.021, 3),
                        ('MXN', 'MXN', 0.007, 3)
                    ) as t(sourceCurrency, targetCurrency, fee, flatFee)),

conversion3 as (
                    select t.* from (values
                        ('USD', 'BDT', 0.021, 3),
                        ('USD', 'BOB', 0.021, 3),
                        ('USD', 'BRL', 0.021, 3),
                        ('USD', 'CLP', 0.021, 3),
                        ('USD', 'COP', 0.021, 3),
                        ('USD', 'CRC', 0.021, 3),
                        ('USD', 'CNY', 0.01, 2),
                        ('USD', 'EC', 0, 25),
                        ('USD', 'MXN', 0.007, 3),
                        ('USD', 'PEN', 0.0175, 3),
                        ('USD', 'PYG', 0.021, 3),
                        ('USD', 'UYU', 0.021, 3),
                        ('MXN', 'MXN', 0.007, 3)
                    ) as t(sourceCurrency, targetCurrency, fee, flatFee)),

 v1 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, con.team_id, w.paid_at, tr.currency, w.revenue, c.fee::numeric(38,8) fee, c.flatFee::numeric(38,8) flatFee,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate,
    w.rates['risks'][tr.currency]::numeric(38,8) fx_risks,
    w.rates['risk']::numeric(38,8) fx_risk
  from {{ref('public_transactions')}} tr
  left join {{ref('public_contracts')}} con on con.id = tr.contract_id
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  left join conversion1 c on w.payload['currency'] = c.targetCurrency and tr.currency = c.sourceCurrency
  where tr.created_at >= '2019-01-01' and tr.created_at < '2020-10-14'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['dlocal'] = 'true'
    and w.status = 'paid'
),
v2 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, con.team_id, w.paid_at, tr.currency, w.revenue, c.fee::numeric(38,8) fee, c.flatFee::numeric(38,8) flatFee,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate,
    w.rates['risks'][tr.currency]::numeric(38,8) fx_risks,
    w.rates['risk']::numeric(38,8) fx_risk
  from {{ref('public_transactions')}} tr
  left join {{ref('public_contracts')}} con on con.id = tr.contract_id
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  left join conversion2 c on w.payload['currency'] = c.targetCurrency and tr.currency = c.sourceCurrency
  where tr.created_at >= '2020-10-14' and tr.created_at < '2021-01-31'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['dlocal'] = 'true'
    and w.status = 'paid'
),
v3 as (
  select tr.id transaction_id, tr.created_at, tr.user_id, con.team_id, w.paid_at, tr.currency, w.revenue, c.fee::numeric(38,8) fee, c.flatFee::numeric(38,8) flatFee,
    abs(tr.amount) amount,
    coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) fx_rate,
    w.rates['risks'][tr.currency]::numeric(38,8) fx_risks,
    w.rates['risk']::numeric(38,8) fx_risk
  from {{ref('public_transactions')}} tr
  left join {{ref('public_contracts')}} con on con.id = tr.contract_id
  left join {{ref('public_withdrawal')}} w on w.internal_tx_id = tr.id
  left join conversion3 c on w.payload['currency'] = c.targetCurrency and tr.currency = c.sourceCurrency
  where tr.created_at >= '2021-02-01' and tr.created_at < '2021-04-16'
    and tr.transaction_type = 'pay_out'
    and w.payment_method = 'bank_transfer'
    and w.payload['dlocal'] = 'true'
    and w.status = 'paid'
)

select 6 as revenue_stream_id, transaction_id, user_id, team_id, paid_at, created_at, currency, amount, fx_rate, fx_risks, fx_risk,
       round(case when revenue IS NOT NULL THEN revenue
            else (amount / fx_rate * (1 + coalesce(fx_risks, fx_risk, 0)) * coalesce(fee,0.021) +coalesce(flatFee,3))
            end,2) as amount_usd, 'dlocal1' as version
from v1
union all
select 6 as revenue_stream_id, transaction_id, user_id, team_id, paid_at, created_at, currency, amount, fx_rate, fx_risks, fx_risk,
       round(case when revenue IS NOT NULL THEN revenue
            else (amount / fx_rate * (1 + coalesce(fx_risks, fx_risk, 0)) * coalesce(fee,0.021) +coalesce(flatFee,3))
            end,2) as amount_usd, 'dlocal20201014' as version
from v2
union all
select 6 as revenue_stream_id, transaction_id, user_id, team_id, paid_at, created_at, currency, amount, fx_rate, fx_risks, fx_risk,
       round(case when revenue IS NOT NULL THEN revenue
            else (amount / fx_rate * (1 + coalesce(fx_risks, fx_risk, 0)) * coalesce(fee,0.021) +coalesce(flatFee,3))
            end,2) as amount_usd, 'dlocal20210201' as version
from v3


/*
-- COMPARISON new VS old
with old as (
    select to_char(TRANSACTIONAT::date, 'YYYY-MM') transaction_date, type, count(1) cnt, sum(amount) amount_usd
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'dlocal' and amount <> 0
    group by 1,2
), new as (
    select to_char(paid_at, 'YYYY-MM') paid_date, revenue_stream, count(1) cnt, sum(amount_usd) amount_usd
    from dev_transformation.dbt_revenue.dlocal
    where paid_at < '2021-08-01' and amount_usd <> 0
    group by 1,2
)
select new.paid_date, new.amount_usd, old.transaction_date, old.amount_usd, new.amount_usd - old.amount_usd as diff, new.cnt - old.cnt cnt_diff
from new
full outer join old on old.transaction_date = new.paid_date and old.type = new.revenue_stream
order by 1
;


-- TEST 1: different amounts
select old.INTERNALTRANSACTIONID, old.createdat, old.paidat, old.amount old_amount, new.paid_at, new.amount_usd new_amount, new.amount_usd - old.amount diff, new.version
from dev_transformation.dbt_revenue.dlocal new
join DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES old on old.INTERNALTRANSACTIONID = new.TRANSACTION_ID
where old.type = new.REVENUE_STREAM
and old.amount <> new.amount_usd;


-- TEST 2: are there any transactions that are in the new table and were not in the old one?
with old as (
    select *
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'dlocal' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.dlocal
    where paid_at < '2021-08-01' and amount_usd <> 0
)
select new.transaction_id, to_char(new.paid_at, 'YYYY-MM-DD') paid_at, new.user_id, new.currency, new.amount_usd
from new
left join old on old.internaltransactionid = new.transaction_id
where old.internaltransactionid is null
order by 2 asc;


-- TEST 3: are there any missing transactions in the new table
with old as (
    select *
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'dlocal' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.dlocal
    where paid_at < '2021-08-01' and amount_usd <> 0
)

select distinct old.internaltransactionid as transactionid, to_char(old.transactionat::date, 'YYYY-MM-DD') transactionat, to_char(old.paidat::date,'YYYY-MM-DD') paidat, to_char(tr.deleted_at::date,'YYYY-MM-DD') transaction_deleted_date, old.amount, old.userid
from old
left join new on new.transaction_id = old.internaltransactionid
left join raw.postgres_rds_public.transaction tr on tr.id = old.internaltransactionid
where new.transaction_id is null
and tr.deleted_at is not null;
 */