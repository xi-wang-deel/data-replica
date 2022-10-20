-- context: https://letsdeel.slack.com/archives/C046R0A19DH/p1666043179541469
-- 1. Still need to understand why Reddit’s shield Rev in September is significantly lower than August even tho,
-- our shield pricing with reddit is 15% of their payments to shield contracts.
-- Inside team Deel Shield, Reddit paid 119,698.07 USD in September and 102,399.42 USD  in August.
-- However, we are only seeing a shield revenue of $11K in September while $26K in August.
/*
 ANSWER:

From Hardik:
- Looking at Reddit in the admin portal, the MSA says 14.5%.
  However, when I look at the team level pricing, for Deel Shield, its listed as custom but there isn’t a percentage listed.
  Rory, can you check pls?
 */
select * from ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION where name ilike '%reddit%'; -- 3562
select to_char(fr.REVENUE_DATE, 'YYYY-MM'), --fr.TEAM_ID,
       round(sum(fr.REVENUE_IN_USD)) total_revenue,
       round(sum(case when fr.REVENUE_STREAM_ID = 5 then fr.REVENUE_IN_USD end)) as shield_reve,
       round(sum(case when fr.REVENUE_STREAM_ID = 5 then fr.REVENUE_IN_USD end) / sum(fr.REVENUE_IN_USD),4) pct
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
where fr.ORGANIZATION_ID = 3562
group by 1--,2
order by 1 desc;

select
       to_char(ISSUED_AT, 'YYYY-MM'), round(sum(MANAGEMENT_FEE_USD)), count(1), count(distinct INVOICE_ID)
from TRANSFORMATION.DBT_REVENUE.REV_SHIELD_NEW_MODEL
where TEAM_ID in (110116)
group by 1
order by 1 desc;

select to_char(ISSUED_AT, 'YYYY-MM'), count(1), round(sum(AMOUNT_USD))
from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES inv
where inv.TEAM_ID = 110116
group by 1
order by 1 desc;

-- 2. Need to understand how shield rev is being counted. Rory said it is based on invoice paid at date, while Piotr said it is based on invoice issue date, so please align.
/* ANSWER:
Shield is always based on the issue date: documentation here: https://www.notion.so/deel/Revenue-documentation-30b0aeeeef8f43eb97fd5cee00918a98
but there are few product problems / inconsistencies here:
- 2485 invoices (51%) issued and paid on the same day
- 458 invoices (9%) issued after paid day
Rory what do you suggest here?
 */
select
    case
        when to_char(ISSUED_AT, 'YYYY-MM-DD') < to_char(PAID_AT, 'YYYY-MM-DD') then '1) Issued before paid'
        when to_char(ISSUED_AT, 'YYYY-MM-DD') = to_char(PAID_AT, 'YYYY-MM-DD') then '2) Issued the same day as paid'
        when to_char(ISSUED_AT, 'YYYY-MM-DD') > to_char(PAID_AT, 'YYYY-MM-DD') then '3) Issued after paid'
        when ISSUED_AT is not null and PAID_AT is null then '4) Issued but not paid yet'
        when ISSUED_AT is null and PAID_AT is not null then '5) Not issued but paid'
    end as category, count(1), round(count(1) / sum(count(1)) over(),4) as pct
from DEV_TRANSFORMATION.DBT_REVENUE.REV_SHIELD_NEW_MODEL
group by 1
order by 1;

select *
from DEV_TRANSFORMATION.DBT_REVENUE.REV_SHIELD_NEW_MODEL
where to_char(ISSUED_AT, 'YYYY-MM-DD') > to_char(PAID_AT, 'YYYY-MM-DD')
order by ISSUED_AT desc;

-- 3. Paddle.com shield rev was counted as August rev instead of September, still not sure why and how to prevent this moving forward.
-- I am wondering why we didn’t charge paddle.com ( org_id = 39265) a shield SaaS rev for Sep,
-- while the August shield SaaS was around 11K USD. Please see the follow two payments receipts
/*
 ANSWER:
- From Hardik: one of the invoices is related to bonus payments while the other is for normal wages where the Shield charge is applied.  Both invoices are for the same time period of Aug 1 - 31st and list out the same contractors, so I don’t believe we are actually missing any shield payments
 */
select * from ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION where name ilike '%paddl%'; -- 39265
select to_char(fr.REVENUE_DATE, 'YYYY-MM'),
       fr.TEAM_ID,
       round(sum(fr.REVENUE_IN_USD)) total_revenue,
       round(sum(case when fr.REVENUE_STREAM_ID = 5 then fr.REVENUE_IN_USD end)) as shield_reve,

       round(sum(case when fr.REVENUE_STREAM_ID = 5 then fr.REVENUE_IN_USD end) / sum(fr.REVENUE_IN_USD),4) pct
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
where fr.ORGANIZATION_ID = 39265
group by 1,2
order by 1 desc;

select *
from DEV_TRANSFORMATION.DBT_REVENUE.REV_SHIELD_NEW_MODEL
where TEAM_ID in (135774);

select *
from TRANSFORMATION.DBT_REVENUE.REV_SHIELD_NEW_MODEL
where INVOICE_ID in (4546012, 4702418); -- no data

select INVOICE_ID, REVENUE_STREAM_ID, to_char(REVENUE_DATE, 'YYYY-MM'), sum(REVENUE_IN_USD)
from ANALYTICS.DBT_REVENUE.FACT_REVENUES
where INVOICE_ID in (4546012, 4702418)
group by 1,2,3
order by 1,2,3;

-- 4. 2u.com shield rev is missing and number of active shield contracts were not aligned between @Rory’s query vs. @Piotr’s dashboard. So please fix and align.


-- 5. Any other clients missing shield rev have similar issue with reddit or paddle.com ? Thanks.

-- RORY:
-- 1. Revenue Recognition, in particular with Reddit. I see in the revenue recognition documentation, Shield revenue is recognised on issue date.
-- This is problematic, as Shield Management fee invoices are only issued when the client clicks to pay their invoice.
-- In the case of reddit, they pay their contractors twice per month on the 17th and the 2nd, causing further issues as revenue would be split
-- across two months, when in reality the management fee was always for the first month.


-- 2. This look, being used by Chris and Shuoo, is not correctly showing Shield contract #
select *
from ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION
where name ilike '%reddit%' or name ilike '%paddle%';

select foa.ORGANIZATION_ID, org.NAME, to_char(foa.date, 'YYYY-MM'),
       foa.TOTAL_CONTRACTS_ACTIVE, foa.TOTAL_REVENUE,
       foa.SHIELD_CONTRACTS_ACTIVE, foa.SHIELD_REVENUE,

       TOTAL_CONTRACTS_ACTIVE, total_eor_contracts_active, contractor_contracts_active, SHIELD_CONTRACTS_ACTIVE,
       foa.TOTAL_CONTRACTS_ACTIVE - foa.total_eor_contracts_active - foa.contractor_contracts_active - foa.SHIELD_CONTRACTS_ACTIVE as diff_1,
       foa.TOTAL_CONTRACTS_ACTIVE_MTD - foa.TOTAL_EOR_CONTRACTS_ACTIVE_MTD - foa.CONTRACTOR_CONTRACTS_ACTIVE_MTD - foa.SHIELD_CONTRACTS_ACTIVE_MTD as diff_2,
       foa.NEW_TOTAL_CONTRACTS_ACTIVE - foa.NEW_TOTAL_EOR_CONTRACTS_ACTIVE - foa.NEW_CONTRACTOR_CONTRACTS_ACTIVE - foa.NEW_SHIELD_CONTRACTS_ACTIVE as diff_3
from DEV_ANALYTICS.DBT_SALES.FACT_ORGANIZATION_ACTIVITY foa
join DEV_ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = foa.ORGANIZATION_ID
where foa.ORGANIZATION_ID in (3562, 39265)
and to_char(foa.date, 'YYYY-MM') in ('2022-07', '2022-08', '2022-09', '2022-10')
order by 1 desc, 3;


-- test on all orgs: can be -1/+1 max (msa contract)
select foa.ORGANIZATION_ID, org.NAME, to_char(foa.date, 'YYYY-MM'),
       foa.TOTAL_CONTRACTS_ACTIVE - foa.total_eor_contracts_active - foa.contractor_contracts_active - foa.SHIELD_CONTRACTS_ACTIVE as diff_1,
       foa.TOTAL_CONTRACTS_ACTIVE_MTD - foa.TOTAL_EOR_CONTRACTS_ACTIVE_MTD - foa.CONTRACTOR_CONTRACTS_ACTIVE_MTD - foa.SHIELD_CONTRACTS_ACTIVE_MTD as diff_2,
       foa.NEW_TOTAL_CONTRACTS_ACTIVE - foa.NEW_TOTAL_EOR_CONTRACTS_ACTIVE - foa.NEW_CONTRACTOR_CONTRACTS_ACTIVE - foa.NEW_SHIELD_CONTRACTS_ACTIVE as diff_3
from DEV_ANALYTICS.DBT_SALES.FACT_ORGANIZATION_ACTIVITY foa
join DEV_ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = foa.ORGANIZATION_ID
where diff_1 <> 0 or diff_2 <> 0 or diff_3 <> 0
order by 1 desc, 3;


-- IMPACT
select prod.DATE, prod.ORGANIZATION_ID, org.NAME,
       ss.SALES_LEAD,
       prod.SHIELD_CONTRACTS_ACTIVE shield_contracts_active_before, dev.SHIELD_CONTRACTS_ACTIVE shield_contracts_active_aftre
from DEV_ANALYTICS.DBT_SALES.FACT_ORGANIZATION_ACTIVITY dev
join ANALYTICS.DBT_SALES.FACT_ORGANIZATION_ACTIVITY prod
    on prod.DATE = dev.DATE
    and prod.ORGANIZATION_ID = dev.ORGANIZATION_ID
    and prod.ACCOUNT_OWNER_ID = dev.ACCOUNT_OWNER_ID
join ANALYTICS.DBT_SALES.DIM_SALESFORCE_USER ss on ss.USER_ID = prod.ACCOUNT_OWNER_ID
join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = prod.ORGANIZATION_ID
where dev.SHIELD_CONTRACTS_ACTIVE <> prod.SHIELD_CONTRACTS_ACTIVE
order by 1 asc