-- TODO
-- fx pain spread, stream id 16
-- https://letsdeel.atlassian.net/browse/DR-3663
-- https://letsdeel.slack.com/archives/C026R1TNVUZ/p1655666493257769

select *
from ANALYTICS.DBT_REVENUE.FACT_REVENUES
where REVENUE_STREAM_ID = 16
and INVOICE_ID in (2474734);

select *
from analytics.dbt_revenue.transactional_revenue
where invoice_id in (2474734)
and REVENUE_STREAM_ID = 16;

select *
from ANALYTICS.DBT_NETSUITE.ns_revenues
where revenue_stream_id = 16
and entity_id in (2474734);
