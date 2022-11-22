-- rev stream split
select to_char(fr.REVENUE_DATE, 'YYYY-MM') mth,
       fr.REVENUE_STREAM_ID, dr.REVENUE_STREAM, dr.REVENUE_CATEGORY,
       count(case when fr.ORGANIZATION_ID is null then 1 end) / count(1) pct,
       round(sum(case when fr.ORGANIZATION_ID is null then REVENUE_IN_USD end) / nullif(sum(REVENUE_IN_USD),0), 4) rev_pct,
       round(sum(case when fr.ORGANIZATION_ID is null then REVENUE_IN_USD end),0) rr
from DEV_ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
join ANALYTICS.DBT_REVENUE.DIM_REVENUE_STREAM dr on dr.REVENUE_STREAM_ID = fr.REVENUE_STREAM_ID
group by 1,2,3,4
order by 7 desc nulls last;

-- monthly split
select to_char(fr.REVENUE_DATE, 'YYYY-MM'), count(case when fr.ORGANIZATION_ID is null then 1 end) / count(1) pct,
       round(sum(case when fr.ORGANIZATION_ID is null then REVENUE_IN_USD end) / sum(REVENUE_IN_USD), 4) rev_pct
from DEV_ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
where fr.REVENUE_STREAM_ID not in (32, 36, 37, 39, 42, 45)
group by 1
order by 1 desc;

-- rev stream split
select fr.REVENUE_STREAM_ID, dr.REVENUE_STREAM, dr.REVENUE_CATEGORY, count(case when fr.ORGANIZATION_ID is null then 1 end) / count(1) pct,
       round(sum(case when fr.ORGANIZATION_ID is null then REVENUE_IN_USD end) / nullif(sum(REVENUE_IN_USD),0), 4) rev_pct,
       round(sum(case when fr.ORGANIZATION_ID is null then REVENUE_IN_USD end),0) rr
from DEV_ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
join ANALYTICS.DBT_REVENUE.DIM_REVENUE_STREAM dr on dr.REVENUE_STREAM_ID = fr.REVENUE_STREAM_ID
where fr.REVENUE_STREAM_ID not in (32, 36, 37, 39, 42, 45)
and to_char(fr.REVENUE_DATE, 'YYYY-MM') = '2022-09'
group by 1,2,3
order by 1 desc;

select to_char(PAID_AT, 'YYYY-MM'),
       round(sum(case when TEAM_ID is null then AMOUNT_USD end)) / sum(AMOUNT_USD) pct,
       round(sum(case when TEAM_ID is null then AMOUNT_USD end)) rev
from DEV_TRANSFORMATION.DBT_REVENUE.REV_FX_PAY_IN_SPREAD
group by 1
order by 3 desc nulls last;

-- monthly changes
with dev as (
    select to_char(revenue_date, 'YYYY-MM') mth, round(sum(case when organization_id is null then revenue_in_usd end)) as new_revenue_without_org
    from DEV_TRANSFORMATION.DBT_REVENUE.fact_revenues_base
    group by 1
), prod as (
    select to_char(revenue_date, 'YYYY-MM') mth, round(sum(case when organization_id is null then revenue_in_usd end)) as old_revenue_without_org
    from TRANSFORMATION.DBT_REVENUE.fact_revenues_base
    group by 1
)
select dev.mth, new_revenue_without_org, old_revenue_without_org, new_revenue_without_org - old_revenue_without_org as unattributed_reve_diff
from dev
join prod on prod.mth = dev.mth
order by 4 asc nulls last;

-- org changes
with dev as (
    select to_char(revenue_date, 'YYYY-MM') mth, ORGANIZATION_ID,
           round(sum(REVENUE_IN_USD)) as old_revenue
    from DEV_ANALYTICS.DBT_REVENUE.FACT_REVENUES
    group by 1,2
), prod as (
    select to_char(revenue_date, 'YYYY-MM') mth, ORGANIZATION_ID,
           round(sum(REVENUE_IN_USD)) as new_revenue
    from ANALYTICS.DBT_REVENUE.FACT_REVENUES
    group by 1,2
)
select dev.mth, dev.ORGANIZATION_ID, replace(org.NAME, ',', '') org_name, new_revenue, old_revenue, new_revenue - old_revenue as diff
from dev
join prod on prod.mth = dev.mth
         and prod.ORGANIZATION_ID = dev.ORGANIZATION_ID
join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = dev.ORGANIZATION_ID
order by 6 desc nulls last;


-- negative impact
select *
from ANALYTICS.DBT_REVENUE.FACT_REVENUES prod
join DEV_ANALYTICS.DBT_REVENUE.FACT_REVENUES dev
    on dev.CONTRACT_ID = prod.CONTRACT_ID
   and dev.INVOICE_ID = prod.INVOICE_ID
   and dev.REVENUE_STREAM_ID = prod.REVENUE_STREAM_ID
where dev.ORGANIZATION_ID <> prod.ORGANIZATION_ID