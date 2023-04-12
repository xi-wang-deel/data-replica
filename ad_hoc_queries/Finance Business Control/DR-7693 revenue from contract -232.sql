select status,
       to_char(issued_at, 'YYYY-MM'),
       count(1), sum(AMOUNT_USD)
from SAND_PIOTRR_TRANSFORMATION.DBT_REVENUE.REV_SAAS_FEES_AND_PREMIUM
where CONTRACT_ID = -232
group by 1,2
order by 1,2;

select to_char(issued_at, 'YYYY-MM'),
       count(1), sum(AMOUNT_USD)
from SAND_PIOTRR_TRANSFORMATION.DBT_REVENUE.REV_SAAS_FEES_AND_PREMIUM
where CONTRACT_ID = -232
group by 1
order by 1;

select CURRENCY, STATUS, to_char(PAID_AT, 'YYYY-MM-DD'), sum(amount), sum(sum(AMOUNT)) over()
from raw.DEEL_PUBLIC.INVOICE
where contract_id = -232
group by 1,2,3;

select to_char(PAID_AT, 'YYYY-MM-DD'), sum(amount), sum(sum(AMOUNT)) over()
from raw.DEEL_PUBLIC.INVOICE
where contract_id = -232
and STATUS in ('paid', 'processing')
group by 1
order by 1;


with prod as (
    select to_char(fr.revenue_date, 'YYYY-MM') reve_mth, round(sum(revenue_in_usd)) prod_revenue
    from analytics.dbt_revenue.fact_revenues fr
    join analytics.dbt_revenue.dim_revenue_stream dr on dr.revenue_stream_id = fr.revenue_stream_id
    where dr.REVENUE_STREAM_ID in (28)
    group by 1
    order by 1
), dev as (
    select to_char(fr.revenue_date, 'YYYY-MM') reve_mth, round(sum(revenue_in_usd)) dev_revenue
    from DEV_ANALYTICS.dbt_revenue.fact_revenues fr
    join DEV_ANALYTICS.dbt_revenue.dim_revenue_stream dr on dr.revenue_stream_id = fr.revenue_stream_id
    where dr.REVENUE_STREAM_ID in (28)
    group by 1
    order by 1
)
select prod.reve_mth, prod_revenue, dev_revenue, dev_revenue - prod_revenue as diff
from prod
join dev on dev.reve_mth = prod.reve_mth
order by 1 desc;


select modification_category, to_char(revenue_date, 'YYYY-MM'), round(sum(revenue_in_usd)) dev_revenue
from ANALYTICS.dbt_revenue.fact_revenues fr
join ANALYTICS.dbt_revenue.dim_revenue_stream dr on dr.revenue_stream_id = fr.revenue_stream_id
group by 1,2
order by 1;

-- fix null org id

select TEAM_ID, count(1), sum(AMOUNT_USD)
from TRANSFORMATION.DBT_REVENUE.REV_SAAS_FEES_AND_PREMIUM
where CONTRACT_ID = -232
group by 1;

select ORGANIZATION_ID, sum(amount), sum(sum(AMOUNT)) over()
from raw.DEEL_PUBLIC.INVOICE
where contract_id = -232
group by 1;

with prod as (
    select to_char(REVENUE_DATE, 'YYYY-MM') as mth,
           round(sum(case when ORGANIZATION_ID is null then REVENUE_IN_USD end)) as prod_val,
           round(sum(case when ORGANIZATION_ID is null then REVENUE_IN_USD end) / sum(REVENUE_IN_USD)*100, 2) as prod_pct
    from TRANSFORMATION.DBT_REVENUE.FACT_REVENUES_BASE
    group by 1
    order by 1 desc
), dev as (
    select to_char(REVENUE_DATE, 'YYYY-MM') as mth,
           round(sum(case when ORGANIZATION_ID is null then REVENUE_IN_USD end)) as dev_val,
           round(sum(case when ORGANIZATION_ID is null then REVENUE_IN_USD end) / sum(REVENUE_IN_USD)*100, 2) as dev_pct
    from sand_piotrR_transformation.DBT_REVENUE.FACT_REVENUES_BASE
    group by 1
    order by 1 desc
)
select prod.mth, prod_val, prod_pct, dev_val, dev_pct,
       prod_val - dev_val as val_diff,
       prod_pct - dev_pct as pct_diff
from prod
join dev on dev.mth = prod.mth
order by 1 desc