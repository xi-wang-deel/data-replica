{{ config(
    materialized = "table",
    schema = "revenue",
    tags = ["revenue"]
) }}


with eor_invoices as (
  select 
    inv.id , 
    inv.status, 
    inv.internal_tx_id, 
    coalesce(pi.issued_at, inv.issued_at) as created_at, 
    inv.currency as contract_currency,
    inv.user_id,
    inv.team_id,
    coalesce(eor.management_comission, 0) as management_comission, 
    inv.rates,
    pi.id as reactivated_invoice_id,
    sum(iff(hr.type = 'management_fee', hr.total, 0)) as management_fee,
    sum(coalesce(hr.deel_commission, 0)) as adjustments
  from 
    {{ ref('public_invoices') }} inv
    join {{ ref('public_contracts') }} c 
        on inv.contract_id = c.id 
        and c.contract_type = 'eor'
    join {{ ref('public_eor_contracts') }} eor_c 
        on eor_c.contract_id = c.id
    join {{ ref('public_eors') }} eor 
        on eor_c.eor_id = eor.id
    left join {{ ref('public_hourly_report') }} hr 
        on hr.invoice_id = inv.id
    left join {{ ref('public_invoices') }} pi 
        on pi.reactivated_id = inv.id
    where 
        inv.status in ('pending','preprocessing','processing','paid','open')
        and inv.type <> 'EOR_DEPOSIT'
    group by 
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10
),

 eor_2 as (
    select 
        'eorRevenues' as revenue_stream, 
        internal_tx_id as transaction_id, 
        contract_currency, 
        created_at,
        user_id,
        team_id,
        rates,
        object_construct('invoiceId', id, 'status', status, 'reactivatedInvoiceId', reactivated_invoice_id) as payload,
        management_fee * management_comission + adjustments as contract_amount,
        coalesce(rates['rates'][contract_currency],1)::numeric(38,8) as fx_rate,
        rates['risks'][contract_currency]::numeric(38,8) as fx_risks,
        rates['risk']::numeric(38,8) as fx_risk
    from eor_invoices
),

conversion as(
    select 
        fxt.created_at::date as created_at_fx, 
        fxt.from_currency, 
        fxt.to_currency, 
        max(fxt.rate) as rate
    from {{ ref('forex') }} fxt
    where 
        fxt.to_currency not in ('USD')
        and fxt.from_currency in ('USD')
    group by 1,2,3
),

eor_3 as (
    select 
        e.revenue_stream, 
        e.transaction_id, 
        e.contract_currency, 
        e.created_at::date as created_at,
        e.user_id,
        e.team_id,
        e.rates, 
        e.contract_amount,
        iff(e.rates is null, null, e.contract_amount/ e.fx_rate * (1 + coalesce(e.fx_risks, e.fx_risk, 0))) as amount_usd
    from eor_2 e
),

v3 as (
    select 
        e.revenue_stream, 
        e.transaction_id, 
        e.contract_currency, 
        e.created_at,
        e.user_id,
        e.team_id,
        e.rates, 
        e.contract_amount, 
        fxt.created_at_fx, 
        e.amount_usd, 
        fxt.to_currency, 
        fxt.rate
    from 
        eor_3 e
        left join conversion fxt
            on e.contract_currency = fxt.to_currency 
            and fxt.created_at_fx = e.created_at
)


select 
    9 as revenue_stream_id, 
    transaction_id, 
    contract_currency as currency, 
    created_at,
    user_id,
    team_id,
    rates, 
    contract_amount, 
    rate,
    round(iff(amount_usd is null, contract_amount/rate, amount_usd), 2) as amount,
    round(iff(amount_usd is null, contract_amount/rate, amount_usd), 2) as amount_usd
from v3



/*
-- COMPARISON new VS old
with old as (
    select to_char(TRANSACTIONAT::date, 'YYYY-MM') transaction_date, type, sum(amount) amount_usd
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'eorRevenues' and amount <> 0
    group by 1,2
), new as (
    select to_char(created_at, 'YYYY-MM') created_at, revenue_stream, sum(amount_usd) amount_usd
    from dev_transformation.dbt_revenue.eor_revenues
    where created_at < '2021-08-01' and amount_usd <> 0
    group by 1,2
)
select new.created_at, new.amount_usd, old.transaction_date, old.amount_usd, new.amount_usd - old.amount_usd as diff
from new
full outer join old on old.transaction_date = new.created_at and old.type = new.revenue_stream
order by 1
;


-- TEST 1: different amounts
select old.INTERNALTRANSACTIONID, old.createdat, old.paidat, old.amount old_amount, new.created_at, new.amount_usd new_amount, new.amount_usd - old.amount diff
from dev_transformation.dbt_revenue.eor_revenues new
join DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES old on old.INTERNALTRANSACTIONID = new.transaction_id
where old.type = new.REVENUE_STREAM
and old.amount <> new.amount_usd;


-- TEST 2: are there any transactions that are in the new table and were not in the old one?
with old as (
    select *
    from DEV_TRANSFORMATION.DBT.STITCH_REVENUES_RDS_REVENUES
    where transactionat < '2021-08-01' and type = 'eorRevenues' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.eor_revenues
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
    where transactionat < '2021-08-01' and type = 'eorRevenues' and amount <> 0
), new as (
    select *
    from dev_transformation.dbt_revenue.eor_revenues
    where created_at < '2021-08-01' and amount_usd <> 0
)

select distinct old.internaltransactionid as transactionid, to_char(old.transactionat::date, 'YYYY-MM-DD') transactionat, to_char(old.paidat::date,'YYYY-MM-DD') paidat, to_char(tr.deleted_at::date,'YYYY-MM-DD') transaction_deleted_date, old.amount, old.userid
from old
left join new on new.transaction_id = old.internaltransactionid
left join raw.postgres_rds_public.transaction tr on tr.id = old.internaltransactionid
where new.transaction_id is null
and tr.deleted_at is not null;
 */