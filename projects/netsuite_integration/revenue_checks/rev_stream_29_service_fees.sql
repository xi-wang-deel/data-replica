-- SOLVED
-- service fees, revenue stream 29
-- https://letsdeel.atlassian.net/browse/DR-3664
-- https://letsdeel.slack.com/archives/C026R1TNVUZ/p1655671077996019?thread_ts=1655666493.257769&cid=C026R1TNVUZ

select *
from ANALYTICS.DBT_REVENUE.FACT_REVENUES
where REVENUE_STREAM_ID = 29
and INVOICE_ID in (2609488, 2654212, 2187147, 2973252)
and REVENUE_IN_USD > 0;

select *
from analytics.dbt_revenue.transactional_revenue
where invoice_id in (2609488, 2654212, 2187147, 2973252)
and REVENUE_STREAM_ID = 29;

select *
from ANALYTICS.DBT_NETSUITE.ns_revenues
where revenue_stream_id = 29
and entity_id in (2609488, 2654212, 2187147, 2973252);

select rev.INVOICE_ID, inv.DEEL_FEE, sum(rev.AMOUNT_USD), sum(rev.DEEL_FEE)
from DEV_TRANSFORMATION.DBT_REVENUE.REV_SERVICE_FEES rev
join raw.DEEL_PUBLIC.INVOICE inv on inv.id = rev.INVOICE_ID
where rev.INVOICE_ID in (2609488, 2654212, 2187147, 2973252)
group by 1,2;

select inv.INVOICE_ID, inv.STATUS, inv.PAID_AT, tr.TRANSACTION_TYPE, inv.root_invoice_id, inv.payment_method, inv.DEEL_FEE
from TRANSFORMATION.DEEL_PUBLIC.TRANSACTIONS_SNAPSHOT tr
join TRANSFORMATION.DEEL_PUBLIC.INVOICES_SNAPSHOT inv on inv.TRANSACTION_ID = tr.TRANSACTION_ID
where tr._FIVETRAN_DELETED = false and tr.DELETED_AT is null and tr.DBT_VALID_TO is null
and inv._FIVETRAN_DELETED = false and inv.DELETED_AT is null and inv.DBT_VALID_TO is null
and inv.INVOICE_ID = 2609488;

with conversion as (
    select
        fxt.conversion_date::date as created_at_fx,
        fxt.from_currency,
        fxt.to_currency,
        avg(fxt.rate) as conv_rate
    from TRANSFORMATION.DBT.FOREX fxt
    group by 1, 2, 3
)
select
    tr.transaction_id,
    tr.created_at,
    tr.profile_id,
    cs.contract_id,
    ifnull(tr.team_id, inv.team_id) as team_id,
    inv.invoice_id,
    inv.invoice_oid,
    inv.paid_at,
    tr.currency,
    coalesce(inv.currency_rates['rates'][tr.currency], 1)::numeric(38,8) as inv_rate,
    iff(tr.currency not like 'USD%' and inv_rate = 1, c.conv_rate, inv_rate) as fx_rate,
    round(abs(inv.deel_fee) /
            iff(count(distinct cs.contract_oid) over(partition by inv.invoice_id, inv.team_id) = 0,
                1,
                count(distinct cs.contract_oid) over(partition by inv.invoice_id, inv.team_id)),2) as deel_fee,
    round(abs(inv.deel_fee / fx_rate) /
            iff(count(distinct cs.contract_oid) over(partition by inv.invoice_id, inv.team_id) = 0,
                1,
                count(distinct cs.contract_oid) over(partition by inv.invoice_id, inv.team_id)),2) as amount_usd,
    'v1' as version,
    te.is_deel_shield
from
    TRANSFORMATION.DEEL_PUBLIC.TRANSACTIONS_SNAPSHOT tr
    join TRANSFORMATION.DEEL_PUBLIC.INVOICES_SNAPSHOT inv
        on tr.transaction_id = inv.transaction_id   -- TODO: #617 Should it be invoice_id?
    left join TRANSFORMATION.DEEL_PUBLIC.TEAMS_SNAPSHOT te
        on tr.team_id = te.team_id
        and te._FIVETRAN_DELETED = false and te.DELETED_AT is null and te.DBT_VALID_TO is null
    left join conversion c
        on tr.currency = c.to_currency
        and inv.paid_at::date = c.created_at_fx
    left join TRANSFORMATION.DEEL_PUBLIC.CONTRACT_SNAPSHOT cs
        on cs.team_id = te.team_id
        and cs.contract_type not in ('eor', 'employee')
        and ifnull(inv.issued_at, inv.created_at) between cs.effective_date and ifnull(cs.completed_at, '2999-12-12')
        and cs._FIVETRAN_DELETED = false and cs.DELETED_AT is null and cs.DBT_VALID_TO is null
where
    inv.status = 'paid'
    and tr.transaction_type = 'pay_in'
    and inv.root_invoice_id is null
    and inv.payment_method is not null
    and tr._FIVETRAN_DELETED = false and tr.DELETED_AT is null and tr.DBT_VALID_TO is null
    and inv._FIVETRAN_DELETED = false and inv.DELETED_AT is null and inv.DBT_VALID_TO is null
    and inv.INVOICE_ID = 2609488;


with prod as (
    select to_char(REVENUE_DATE, 'YYYY-MM') mth, round(sum(REVENUE_IN_USD),4) prod_reve
    from ANALYTICS.DBT_REVENUE.FACT_REVENUES
    where REVENUE_STREAM_ID = 29
    --and INVOICE_ID = 2609488
    group by 1
), dev as  (
    select to_char(REVENUE_DATE, 'YYYY-MM') mth, round(sum(REVENUE_IN_USD),4) dev_reve
    from DEV_ANALYTICS.DBT_REVENUE.FACT_REVENUES
    where REVENUE_STREAM_ID = 29
    --and INVOICE_ID = 2609488
    group by 1
)
select prod.mth, prod_reve, dev_reve, dev_reve - prod_reve as diff
from prod
join dev on dev.mth = prod.mth
order by 1 desc
