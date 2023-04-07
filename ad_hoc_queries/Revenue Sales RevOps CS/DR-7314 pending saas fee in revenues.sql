------------------------------------------------------------------------------------------------------------
-- service fee - general monthly check - PROD / DEV revenue
with dev as (
    select to_char(ISSUED_AT, 'YYYY-MM') mth, count(1) dev_cnt, round(sum(AMOUNT_USD)) dev_reve
    from DEV_TRANSFORMATION.DBT_REVENUE.REV_SERVICE_FEES
    group by 1
    order by 1
), prod as (
    select to_char(ISSUED_AT, 'YYYY-MM') mth, count(1) prod_cnt, round(sum(AMOUNT_USD)) prod_reve
    from TRANSFORMATION.DBT_REVENUE.REV_SERVICE_FEES
    group by 1
    order by 1
)
select dev.mth,
       dev.dev_cnt, prod.prod_cnt, dev.dev_cnt - prod.prod_cnt as cnt_diff, sum(sum(dev.dev_cnt - prod.prod_cnt)) over() cnt_d_t,
       dev.dev_reve, prod.prod_reve, dev.dev_reve - prod.prod_reve, sum(sum(dev.dev_reve - prod.prod_reve)) over() rev_d_t
from dev
join prod on prod.mth = dev.mth
group by 1,2,3,4,6,7,8
order by 1 desc;

------------------------------------------------------------------------------------------------------------
-- reve per status
select status, count(1) dev_cnt, round(sum(AMOUNT_USD)) dev_reve
from DEV_TRANSFORMATION.DBT_REVENUE.REV_SERVICE_FEES
group by 1
order by 1;

select round(sum(amount_usd)) from DEV_TRANSFORMATION.DBT_REVENUE.REV_SERVICE_FEES;
-- with PAYMENT_METHOD required: 4 538 489
-- without PAYMENT_METHOD required: 5 610 275

------------------------------------------------------------------------------------------------------------
-- service fee teams structure check
with dev as (
    select TEAM_ID, count(1) dev_cnt, round(sum(AMOUNT_USD)) dev_reve
    from DEV_TRANSFORMATION.DBT_REVENUE.REV_SERVICE_FEES
    group by 1
    order by 1
), prod as (
    select TEAM_ID, count(1) prod_cnt, round(sum(AMOUNT_USD)) prod_reve
    from TRANSFORMATION.DBT_REVENUE.REV_SERVICE_FEES
    group by 1
    order by 1
)
select dev.TEAM_ID, org.NAME as org_name,
       dev.dev_cnt, prod.prod_cnt, dev.dev_cnt - prod.prod_cnt as cnt_diff, sum(sum(dev.dev_cnt - prod.prod_cnt)) over() cnt_d_t,
       dev.dev_reve, prod.prod_reve, dev.dev_reve - prod.prod_reve, sum(sum(dev.dev_reve - prod.prod_reve)) over() rev_d_t
from dev
join prod on prod.TEAM_ID = dev.TEAM_ID
left join ANALYTICS.DBT_POSTGRES_RDS.DIM_TEAM tt on tt.TEAM_ID = dev.TEAM_ID
left join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = tt.ORGANIZATION_ID
where cnt_diff <> 0
group by 1,2,3,4,5,7,8,9
order by cnt_diff desc;

-- check if there are any big changes in the teams -> org strucutre, since we take team_id from invoice, and not from transaction
with dev as (
    select INVOICE_ID, TEAM_ID, sum(AMOUNT_USD) dev_reve
    from DEV_TRANSFORMATION.DBT_REVENUE.REV_SERVICE_FEES
    group by 1, 2
), prod as (
    select INVOICE_ID, TEAM_ID, sum(AMOUNT_USD) prod_reve
    from TRANSFORMATION.DBT_REVENUE.REV_SERVICE_FEES
    group by 1, 2
)
select dev.*,
       prod_org.COMPANY_SEGMENT, prod_org.NAME,
       dev_org.COMPANY_SEGMENT, dev_org.NAME
from dev
join prod on prod.INVOICE_ID = dev.INVOICE_ID
join ANALYTICS.DBT_POSTGRES_RDS.DIM_TEAM prod_t on prod_t.TEAM_ID = prod.TEAM_ID
join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION prod_org on prod_org.ORGANIZATION_ID = prod_t.ORGANIZATION_ID
join ANALYTICS.DBT_POSTGRES_RDS.DIM_TEAM dev_t on dev_t.TEAM_ID = dev.TEAM_ID
join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION dev_org on dev_org.ORGANIZATION_ID = dev_t.ORGANIZATION_ID
where dev.TEAM_ID <> prod.TEAM_ID
order by dev_reve desc;

------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------
-- saasFees (rev_saas_fees_and_premium)
-- general monthly check - PROD / DEV revenue
with dev as (
    select to_char(ISSUED_AT, 'YYYY-MM') mth, count(1) dev_cnt, round(sum(AMOUNT_USD)) dev_reve
    from DEV_TRANSFORMATION.DBT_REVENUE.REV_SAAS_FEES_AND_PREMIUM
    group by 1
    order by 1
), prod as (
    select to_char(ISSUED_AT, 'YYYY-MM') mth, count(1) prod_cnt, round(sum(AMOUNT_USD)) prod_reve
    from TRANSFORMATION.DBT_REVENUE.REV_SAAS_FEES_AND_PREMIUM
    group by 1
    order by 1
)
select dev.mth,
       dev.dev_cnt, prod.prod_cnt, dev.dev_cnt - prod.prod_cnt as cnt_diff, sum(sum(dev.dev_cnt - prod.prod_cnt)) over() cnt_d_t,
       dev.dev_reve, prod.prod_reve, dev.dev_reve - prod.prod_reve, sum(sum(dev.dev_reve - prod.prod_reve)) over() rev_d_t
from dev
join prod on prod.mth = dev.mth
group by 1,2,3,4,6,7,8
order by 1 desc;


-- reve per status
select status, count(1) dev_cnt, round(sum(AMOUNT_USD)) dev_reve, round(sum(AMOUNT_USD)) / count(1) avg_r
from DEV_TRANSFORMATION.DBT_REVENUE.REV_SAAS_FEES_AND_PREMIUM
group by 1
order by 1;

------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------
-- rev_contractual_rev
with dev as (
    select to_char(paid_at, 'YYYY-MM') mth, count(1) dev_cnt, round(sum(amount_usd)) dev_reve
    from DEV_TRANSFORMATION.DBT_REVENUE.REV_CONTRACTUAL_REV
    group by 1
    order by 1
), prod as (
    select to_char(paid_at, 'YYYY-MM') mth, count(1) prod_cnt, round(sum(amount_usd)) prod_reve
    from TRANSFORMATION.DBT_REVENUE.REV_CONTRACTUAL_REV
    group by 1
    order by 1
)
select dev.mth,
       dev.dev_cnt, prod.prod_cnt, dev.dev_cnt - prod.prod_cnt as cnt_diff, sum(sum(dev.dev_cnt - prod.prod_cnt)) over() cnt_d_t,
       dev.dev_reve, prod.prod_reve, dev.dev_reve - prod.prod_reve, sum(sum(dev.dev_reve - prod.prod_reve)) over() rev_d_t
from dev
join prod on prod.mth = dev.mth
group by 1,2,3,4,6,7,8
order by 1 desc;

select status, count(1) dev_cnt, round(sum(AMOUNT_USD)) dev_reve, round(sum(AMOUNT_USD)) / count(1) avg_r
from DEV_TRANSFORMATION.DBT_REVENUE.REV_CONTRACTUAL_REV
group by 1
order by 1;

------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------
-- final reve comparison
with dev as (
    select to_char(REVENUE_DATE, 'YYYY-MM') mth, count(1) dev_cnt, round(sum(REVENUE_IN_USD)) dev_reve
    from DEV_ANALYTICS.DBT_REVENUE.FACT_REVENUES
    where REVENUE_STREAM_ID in (28, 29)
    group by 1
    order by 1
), prod as (
    select to_char(REVENUE_DATE, 'YYYY-MM') mth, count(1) prod_cnt, round(sum(REVENUE_IN_USD)) prod_reve
    from ANALYTICS.DBT_REVENUE.FACT_REVENUES
    where REVENUE_STREAM_ID in (28, 29)
    group by 1
    order by 1
)
select dev.mth,
       dev.dev_cnt, prod.prod_cnt, dev.dev_cnt - prod.prod_cnt as cnt_diff, sum(sum(dev.dev_cnt - prod.prod_cnt)) over() cnt_d_t,
       dev.dev_reve, prod.prod_reve, dev.dev_reve - prod.prod_reve, sum(sum(dev.dev_reve - prod.prod_reve)) over() rev_d_t
from dev
join prod on prod.mth = dev.mth
group by 1,2,3,4,6,7,8
order by 1 desc;


select count(1) dev_cnt, round(sum(REVENUE_IN_USD)) dev_reve
from ANALYTICS.DBT_REVENUE.FACT_REVENUES;

-- DEV_CNT,DEV_REVE
-- 22 322 629,  247 892 863
--  9 577 880,   245 851 953

------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------
-- duplicates
with inp as (
    select REVENUE_KEY, count(1)
    from DEV_ANALYTICS.DBT_REVENUE.FACT_REVENUES
    group by 1
    having count(1) > 1
    order by 2 desc
)
select rr.REVENUE_STREAM_ID, count(1)
from DEV_ANALYTICS.DBT_REVENUE.FACT_REVENUES rr
join inp on inp.REVENUE_KEY = rr.REVENUE_KEY
group by 1;

select *
from DEV_ANALYTICS.DBT_REVENUE.FACT_REVENUES
where REVENUE_KEY = 'e11da3fb02585bbedb61becc74f6f7e6';

select *
from DEV_TRANSFORMATION.DBT_REVENUE.REV_SERVICE_FEES
where INVOICE_ID = 6265473;


-- final check
select to_char(fr.REVENUE_DATE, 'YYYY-MM') mth, fr.REVENUE_STREAM_ID, dr.REVENUE_STREAM,
       round(sum(fr.REVENUE_IN_USD)) dev_reve,
       round(sum(sum(fr.REVENUE_IN_USD)) over(partition by mth)) dev_reve
from DEV_ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
join ANALYTICS.DBT_REVENUE.DIM_REVENUE_STREAM dr on dr.REVENUE_STREAM_ID = fr.REVENUE_STREAM_ID
where 1=1--to_char(REVENUE_DATE, 'YYYY-MM') in ('2023-02')
and fr.status = 'failed'
group by 1,2,3
order by 1, 4 desc;

--
select status,
       round(sum(REVENUE_IN_USD)) dev_reve
from ANALYTICS.DBT_REVENUE.FACT_REVENUES rev
where status = 'failed'
group by 1
order by 1 desc,2;

