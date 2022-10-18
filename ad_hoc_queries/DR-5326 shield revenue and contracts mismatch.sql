-- context: https://letsdeel.slack.com/archives/C046R0A19DH/p1666043179541469
-- 1. Still need to understand why Reddit’s shield Rev in September is significantly lower than August even tho,
-- our shield pricing with reddit is 15% of their payments to shield contracts.
-- Inside team Deel Shield, Reddit paid 119,698.07 USD in September and 102,399.42 USD  in August.
-- However, we are only seeing a shield revenue of $11K in September while $26K in August.
select * from ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION where name ilike '%reddit%'; -- 3562
select to_char(fr.REVENUE_DATE, 'YYYY-MM'),
       round(sum(fr.REVENUE_IN_USD)) total_revenue,
       round(sum(case when fr.REVENUE_STREAM_ID = 5 then fr.REVENUE_IN_USD end)) as shield_reve,

       round(sum(case when fr.REVENUE_STREAM_ID = 5 then fr.REVENUE_IN_USD end) / sum(fr.REVENUE_IN_USD),4) pct
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
where fr.ORGANIZATION_ID = 3562
group by 1
order by 1 desc;

-- 2. Need to understand how shield rev is being counted. Rory said it is based on invoice paid at date, while Piotr said it is based on invoice issue date, so please align.
/* ANSWER:
Shield is always based on the issue date: documentation here: https://www.notion.so/deel/Revenue-documentation-30b0aeeeef8f43eb97fd5cee00918a98
but the problem is that we issue invoices only after client clicks 'pay'.
 */


-- 3. Paddle.com shield rev was counted as August rev instead of September, still not sure why and how to prevent this moving forward.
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

-- 4. 2u.com shield rev is missing and number of active shield contracts were not aligned between @Rory’s query vs. @Piotr’s dashboard. So please fix and align.


-- 5. Any other clients missing shield rev have similar issue with reddit or paddle.com ? Thanks.

-- RORY:
-- 1. Revenue Recognition, in particular with Reddit. I see in the revenue recognition documentation, Shield revenue is recognised on issue date.
-- This is problematic, as Shield Management fee invoices are only issued when the client clicks to pay their invoice.
-- In the case of reddit, they pay their contractors twice per month on the 17th and the 2nd, causing further issues as revenue would be split
-- across two months, when in reality the management fee was always for the first month.


-- 2. This look, being used by Chris and Shuoo, is not correctly showing Shield contract #