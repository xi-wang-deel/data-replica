-- https://docs.google.com/spreadsheets/d/1xbGDZ7YUfrp7KCFQ70IkG3ypsvdPJjwy/edit#gid=1541008935
-- 1 EOQ ARR per org
select
       case
           when org.ORGANIZATION_ID is not null then org.ORGANIZATION_ID::text
           when dr.BOD_REVENUE_CATEGORY = 'Legalpad' then 'Legalpad customer'
           when dr.BOD_REVENUE_CATEGORY = 'zeitgold' then 'Zeitgold customer'
           when dr.BOD_REVENUE_CATEGORY = 'global_payroll' then 'Global payroll customer'
           when dr.BOD_REVENUE_CATEGORY = 'roots' then 'Roots customer'
           when dr.REVENUE_STREAM = 'benefitsShare' then 'Benefits Share customer'
           else '-1'
       end as org_id,
       replace(org.NAME, ',') org_name, org.COMPANY_SEGMENT, org.BILLING_COUNTRY_CODE,
       case
           when dr.BOD_REVENUE_CATEGORY in ('advance', 'card', 'WeWork Access Fee', 'Background Checks Fee', 'Equipment rental fee') then 'other'
           else dr.BOD_REVENUE_CATEGORY
       end as BOD_REVENUE_CATEGORY,
       date_trunc(month, fr.REVENUE_DATE) eoq,
       round(sum(fr.ARR_IN_USD)) arr_in_usd
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
left join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = fr.ORGANIZATION_ID
join ANALYTICS.DBT_REVENUE.DIM_REVENUE_STREAM dr on dr.REVENUE_STREAM_ID = fr.REVENUE_STREAM_ID
where date_trunc(month, fr.REVENUE_DATE) = (date_trunc(quarter, fr.REVENUE_DATE)+interval '1 quarter' - interval '1 month')
group by 1,2,3,4,5,6
order by 1, 6 asc;


-- 2 per month
select date_trunc(month, fr.REVENUE_DATE) mth,
       round(sum(fr.ARR_IN_USD)) arr_in_usd
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
left join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = fr.ORGANIZATION_ID
join ANALYTICS.DBT_REVENUE.DIM_REVENUE_STREAM dr on dr.REVENUE_STREAM_ID = fr.REVENUE_STREAM_ID
group by 1
order by 1

-- 3 ARR/customer for Oct
select case
           when org.ORGANIZATION_ID is not null then org.ORGANIZATION_ID::text
           when dr.BOD_REVENUE_CATEGORY = 'Legalpad' then 'Legalpad customer'
           when dr.BOD_REVENUE_CATEGORY = 'zeitgold' then 'Zeitgold customer'
           when dr.BOD_REVENUE_CATEGORY = 'global_payroll' then 'Global payroll customer'
           when dr.BOD_REVENUE_CATEGORY = 'roots' then 'Roots customer'
           when dr.REVENUE_STREAM = 'benefitsShare' then 'Benefits Share customer'
           else '-1'
       end as org_id,
       replace(org.NAME, ',') org_name, org.COMPANY_SEGMENT, org.BILLING_COUNTRY_CODE,
       case
           when dr.BOD_REVENUE_CATEGORY in ('advance', 'card', 'WeWork Access Fee', 'Background Checks Fee', 'Equipment rental fee') then 'other'
           else dr.BOD_REVENUE_CATEGORY
       end as BOD_REVENUE_CATEGORY,
       date_trunc(month, fr.REVENUE_DATE) mth,
       round(sum(fr.ARR_IN_USD)) arr_in_usd
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
left join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = fr.ORGANIZATION_ID
join ANALYTICS.DBT_REVENUE.DIM_REVENUE_STREAM dr on dr.REVENUE_STREAM_ID = fr.REVENUE_STREAM_ID
where to_char(fr.REVENUE_DATE, 'YYYY-MM') = '2022-10'
group by 1,2,3,4,5,6
order by 1, 6 asc;




