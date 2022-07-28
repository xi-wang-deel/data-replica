-- Group contracts not included in Looker revenues
-- https://letsdeel.atlassian.net/browse/DR-4108
select comp.*,
       fi.TYPE, fi.CONTRACT_ID, fi.CONTRACTOR_PROFILE_ID, fi.CLIENT_PROFILE_ID
from ANALYTICS.DBT_NETSUITe.ns_revenue_check_stream_28 comp
join ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES fi on fi.INVOICE_ID = comp.entity_id
where comp.revenue_month in ('2022-01-01', '2022-02-01', '2022-03-01', '2022-04-01')
and comp.looker_revenue is null and comp.ns_revenue is not null;

select *
from ANALYTICS.DBT_NETSUITE.ns_revenues
where entity_id in (2611427);

-- double counting in Netsuite?
select comp.*,
       fi.TYPE, fi.CONTRACT_ID, fi.CONTRACTOR_PROFILE_ID, fi.CLIENT_PROFILE_ID
from ANALYTICS.DBT_NETSUITe.ns_revenue_check_stream_28 comp
join ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES fi on fi.INVOICE_ID = comp.entity_id
where comp.revenue_month in ('2022-01-01', '2022-02-01', '2022-03-01', '2022-04-01')
and comp.ns_revenue >= comp.looker_revenue * 2
and fi.CONTRACT_ID != -200;

-- No revenues in NS
select comp.*, fi.TYPE, fi.CONTRACT_ID, fi.CONTRACTOR_PROFILE_ID, fi.CLIENT_PROFILE_ID
from ANALYTICS.DBT_NETSUITe.ns_revenue_check_stream_28 comp
join ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES fi on fi.INVOICE_ID = comp.parent_invoice_id
where comp.revenue_month in ('2022-01-01', '2022-02-01', '2022-03-01', '2022-04-01')
and comp.looker_revenue is not null and comp.ns_revenue is null;

select *
from ANALYTICS.DBT_NETSUITE.ns_revenues
where entity_id in (2441068, 2359053, 2385670);

select *
from ANALYTICS.DBT_REVENUE.TRANSACTIONAL_REVENUE
where PARENT_INVOICE_ID in (2441068, 2359053, 2385670)
and REVENUE_STREAM_ID = 28;