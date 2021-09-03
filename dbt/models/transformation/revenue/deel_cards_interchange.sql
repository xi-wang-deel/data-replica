{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}

with v1 as (
  select  'deelCardsInterchange' as revenue_stream, c.id as transaction_id, cr.user_id,  c.created_at, c.paid_at, c.interchange_fee::float as amount_sgd, c.currency, c.settlement_currency,
  OBJECT_CONSTRUCT('refNumber', c.reference, 'authCode', c.data['authorization_code'], 'cardHashId', c.card, 'clientHashId', c.client) as payload
  from {{ref('payments_credit_card')}} c
  left join {{ref('cards_cards')}} cr on cr.id = c.id
    where c.status = 'SUCCESS'
    --GROUP BY 1, 2,3
),

conversion as(select fxt.created_at::date as created_at_fx, fxt.from_currency, fxt.to_currency, max(fxt.rate) as rate
                from {{ref('forex')}} fxt
                where fxt.to_currency  IN ('SGD')
                and  fxt.from_currency  in ('USD')
                group by 1,2,3
    ),

v3 as (

select e.revenue_stream, e.transaction_id, e.user_id, e.created_at, e.settlement_currency, e.currency,
    e.paid_at, e.amount_sgd, e.payload, fxt.created_at_fx, fxt.to_currency, fxt.rate
from v1 e
left join conversion fxt
on e.settlement_currency = fxt.to_currency and fxt.created_at_fx = e.created_at
    )


select revenue_stream, transaction_id, currency, created_at, paid_at,
    user_id, rate,
    (amount_sgd/ rate) as amount_usd
from v3



/*
TEST: New VS OLD data: https://docs.google.com/spreadsheets/d/1VSyZBZ6AHQBI5OYT2RpkSY3G3CyV1RfNC1-aQYzf448/edit#gid=0
NEW:
    select to_char(PAID_AT, 'YYYY-MM'), sum(amount_usd)
    from analytics.dbt_revenue.fact_revenues
    where revenue_stream = 'deelCardsInterchange'
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'deelCardsInterchange'
    group by 1
    order by 1
 /*
-- COMPARISON new VS old
with old as (
    select to_char(TRANSACTIONAT::date, 'YYYY-MM') transaction_date, type, sum(amount) amount_usd
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-09-01' and type = 'deelCardsInterchange' and amount <> 0
    group by 1,2
), new as (
    select to_char(created_at, 'YYYY-MM') created_at, revenue_stream, sum(amount_usd) amount_usd
    from dev_transformation.dbt_revenue.deel_cards_interchange
    where created_at < '2021-09-01' and amount_usd <> 0
    group by 1,2
)
select new.created_at, new.amount_usd, old.transaction_date, old.amount_usd, new.amount_usd - old.amount_usd as diff
from new
full outer join old on old.transaction_date = new.created_at and old.type = new.revenue_stream
order by 1
;


-- TEST 1: different amounts
select old.INTERNALTRANSACTIONID, old.createdat, old.paidat, old.amount old_amount, new.paid_at, new.amount_usd new_amount, new.amount_usd - old.amount diff
from dev_transformation.dbt_revenue.deel_cards_interchange new
join DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES old on old.INTERNALTRANSACTIONID = new.transaction_id
where old.type = new.REVENUE_STREAM
and old.amount <> new.amount_usd;


-- TEST 2: are there any transactions that are in the new table and were not in the old one?
with old as (
    select *
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'deelCardsInterchange' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.deel_cards_interchange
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
    where transactionat < '2021-08-01' and type = 'deelCardsInterchange' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.deel_cards_interchange
    where created_at < '2021-08-01' and amount_usd <> 0
)

select distinct old.internaltransactionid as transactionid, to_char(old.transactionat::date, 'YYYY-MM-DD') transactionat, to_char(old.paidat::date,'YYYY-MM-DD') paidat, to_char(tr.deleted_at::date,'YYYY-MM-DD') transaction_deleted_date, old.amount, old.userid
from old
left join new on new.transaction_id = old.internaltransactionid
left join raw.postgres_rds_public.transaction tr on tr.id = old.internaltransactionid
where new.transaction_id is null
and tr.deleted_at is not null;
 */