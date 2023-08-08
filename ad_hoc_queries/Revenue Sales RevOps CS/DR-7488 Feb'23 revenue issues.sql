------------------------------------------------------------------------------------------------------------------------------
-- 1. Too many skipped invoices in Feb'23
select to_char(inv.ISSUED_AT, 'YYYY-MM') issue_month,
       count(1) as total_invoices,
       count(case when inv.STATUS = 'skipped' then 1 end) skipped_invoices,
       skipped_invoices / total_invoices
from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES inv
where inv.ISSUED_AT < '2023-03-01'
group by 1
order by 1 desc;


------------------------------------------------------------------------------------------------------------------------------
-- 2. We didn't issue all invoices to clients
with issued_invoices as (
    select inv.CONTRACT_ID,
           count(case when to_char(inv.ISSUED_AT, 'YYYY-MM') in ('2023-01') and inv.status in ('processing', 'paid') then 1 end) jan_processing_or_paid,
           count(case when to_char(inv.ISSUED_AT, 'YYYY-MM') in ('2023-02') and inv.status in ('processing', 'paid') then 1 end) feb_processing_or_paid
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES inv
    where inv.STATUS in ('pending', 'processing', 'paid')
    and to_char(inv.ISSUED_AT, 'YYYY-MM') in ('2022-12', '2023-01', '2023-02')
    and inv.CONTRACT_ID > 0
    group by 1
), feb_reve as (
    select contract_id,
           sum(case when to_char(fr.REVENUE_DATE, 'YYYY-MM') in ('2023-01') then revenue_in_usd end) jan_revenue_in_usd,
           sum(case when to_char(fr.REVENUE_DATE, 'YYYY-MM') in ('2023-02') then revenue_in_usd end) feb_revenue_in_usd
    from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
    where to_char(fr.REVENUE_DATE, 'YYYY-MM') in ('2023-01', '2023-02')
    group by 1
)
select
    cc.CONTRACT_ID, cc.CONTRACT_TYPE, cc.CONTRACT_STATUS,
    ii.jan_processing_or_paid, fr.jan_revenue_in_usd,
    ii.feb_processing_or_paid, fr.feb_revenue_in_usd
from ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS_ACTIVITY cc
join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = cc.ORGANIZATION_ID
join issued_invoices ii on ii.CONTRACT_ID = cc.CONTRACT_ID
left join feb_reve fr on fr.CONTRACT_ID = cc.CONTRACT_ID
where date = '2022-02-28'
and cc.CONTRACT_STATUS in ('in_progress')
--and cc.CONTRACT_TYPE in ('payg_milestones', 'ongoing_time_based')
and jan_processing_or_paid = 1 and feb_processing_or_paid = 0
and (feb_revenue_in_usd = 0 or feb_revenue_in_usd is null);


select *
from ANALYTICS.DBT_REVENUE.FACT_REVENUES
where CONTRACT_ID = 290563
order by REVENUE_DATE desc;

select *
from TRANSFORMATION.DBT_REVENUE.REV_SAAS_FEES_AND_PREMIUM
where CONTRACT_ID = 275344;

-- 3. Number of active contractors decreased
select to_char(DATE, 'YYYY-MM') date,
       sum(CONTRACTOR_CONTRACTS_ACTIVE) as CONTRACTOR_CONTRACTS_ACTIVE,
       round(sum(CONTRACTOR_REVENUE)) as CONTRACTOR_REVENUE
from ANALYTICS.DBT_SALES.FACT_ORGANIZATION_ACTIVITY
where date < '2023-03-01'
group by 1
order by 1 desc

-- 4. FX rates? If volume of issued invoices increased, then there has to be something with fx

-- 5. Feb has 28 days, and by mistake we moved some invoices to March
select to_char(inv.ISSUED_AT, 'a - DD') issue_month,
       count(case when to_char(inv.ISSUED_AT, 'YYYY-MM') = '2023-01' then 1 end) as total_invoices_jan,
       count(case when to_char(inv.ISSUED_AT, 'YYYY-MM') = '2023-02' then 1 end) as total_invoices_feb,
       count(case when to_char(inv.ISSUED_AT, 'YYYY-MM') = '2023-03' then 1 end) as total_invoices_march
from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES inv
where to_char(inv.ISSUED_AT, 'YYYY-MM') in ('2023-01', '2023-02', '2023-03')
group by 1
order by 1 asc;

-- 6. Some clients converted contractors to EORs

-- 7. Discuounts started in Feb


-- 8. Saas feed not generated for work invoice
