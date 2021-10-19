{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}


with conversions as (
    select * from (values
        ('USD', 'ARS',      0.0175, 3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'BRL',      0.021,  3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'CLP',      0.021,  3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'COP',      0.021,  3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'Ecuador',  0,      35, '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'MXN',      0.007,  3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'PEN',      0.0175, 3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'PYG',      0.021,  3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'UYU',      0.021,  3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('MXN', 'MXN',      0.007,  3,  '2019-01-01', '2020-10-14', 'dlocal1'),
        ('USD', 'BDT',      0.021,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'BOB',      0.021,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'BRL',      0.021,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'CLP',      0.021,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'COP',      0.021,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'Ecuador',  0,      25, '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'MXN',      0.007,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'PEN',      0.0175, 3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'PYG',      0.021,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'UYU',      0.021,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('MXN', 'MXN',      0.007,  3,  '2020-10-14', '2021-01-31', 'dlocal20201014'),
        ('USD', 'BDT',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'BOB',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'BRL',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'CLP',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'COP',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'CRC',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'CNY',      0.01,   2,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'EC',       0,      25, '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'MXN',      0.007,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'PEN',      0.0175, 3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'PYG',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('USD', 'UYU',      0.021,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201'),
        ('MXN', 'MXN',      0.007,  3,  '2021-02-01', '2021-04-16', 'dlocal20210201')
    ) as t(sourceCurrency, targetCurrency, fee, flatFee, start_date, stop_date, version)
),

versions as (
    select distinct
        start_date,
        stop_date,
        version
    from conversions
),

base as (
    select 
        tr.transaction_id, 
        tr.created_at, 
        tr.profile_id, 
        tr.invoice_id,
        tr.team_id,
        w.paid_at, 
        tr.currency, 
        w.revenue, 
        c.fee::numeric(38,8) as fee, 
        c.flatFee::numeric(38,8) as flatFee,
        abs(tr.amount) as amount,
        ifNull(w.rates['rates'][tr.currency], 1)::numeric(38,8) as fx_rate,
        w.rates['risks'][tr.currency]::numeric(38,8) as fx_risks,
        w.rates['risk']::numeric(38,8) as fx_risk,
        v.version,
        {{ dbt_greatest(['tr.dbt_valid_from', 'w.dbt_valid_from']) }} as valid_from,
        {{ stop_date([{'tr':true}, {'w':false}]) }} as stop_date
    from 
        {{ ref('transactions_snapshot') }} tr
        join versions v
            on tr.created_at >= v.start_date
            and tr.created_at < v.stop_date
        left join {{ ref('withdrawal_snapshot') }} w 
            on w.transaction_id = tr.transaction_id
            and {{ join_snapshots('w', 'tr') }} 
        left join conversions c 
            on w.payload['currency'] = c.targetCurrency 
            and tr.currency = c.sourceCurrency
            and v.version = c.version
    where
        tr.transaction_type = 'pay_out'
        and w.payment_method = 'bank_transfer'
        and w.payload['dlocal'] = 'true'
        and w.status = 'paid'
)

select 
    transaction_id, 
    profile_id, 
    invoice_id,
    team_id,
    paid_at, 
    created_at, 
    currency, 
    amount,
    fx_rate, 
    fx_risks,
    fx_risk,
    round(iff(revenue is not null, revenue,
            amount / fx_rate * (1 + coalesce(fx_risks, fx_risk, 0)) * ifNull(fee,0.021) + ifNull(flatFee,3)
    ), 2) as amount_usd,
    version,
    valid_from,
    stop_date
from base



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