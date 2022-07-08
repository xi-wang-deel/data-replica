-- TODO
-- fx pain spread, stream id 16
-- https://letsdeel.atlassian.net/browse/DR-3663
-- https://letsdeel.slack.com/archives/C026R1TNVUZ/p1655666493257769

select INVOICE_ID, fr.REVENUE_STREAM_ID, rs.REVENUE_STREAM, sum(REVENUE_IN_LOCAL_CURRENCY), sum(REVENUE_IN_USD)
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
join ANALYTICS.DBT_REVENUE.DIM_REVENUE_STREAM rs on rs.REVENUE_STREAM_ID = fr.REVENUE_STREAM_ID
where INVOICE_ID in (2474734)
group by 1,2,3
order by 1,2;

select *
from analytics.dbt_revenue.transactional_revenue
where invoice_id in (2474734);

select *
from ANALYTICS.DBT_NETSUITE.ns_revenues
where entity_id in (2474734);


-- ISSUE #1 - no Spread payin 0.03 (16)
select inv.id, PAYMENT_METHOD_FEES, inv.AMOUNT, PAYMENT_AMOUNT, STATUS, ROOT_INVOICE_ID, inv.EXCHANGE_FEE
from raw.DEEL_PUBLIC.INVOICE inv
where inv.id = 2474734
and STATUS = 'paid'
and ROOT_INVOICE_ID is null;

-- ISSUE #2 - no saas fee 21.63 (28)
select inv.id, PAYMENT_METHOD_FEES, inv.AMOUNT, PAYMENT_AMOUNT, STATUS, ROOT_INVOICE_ID, inv.EXCHANGE_FEE, inv.contract_id
from raw.DEEL_PUBLIC.INVOICE inv
where inv.id = 2474734;


select *
from raw.DEEL_PUBLIC.CONTRACT
where id = -200;