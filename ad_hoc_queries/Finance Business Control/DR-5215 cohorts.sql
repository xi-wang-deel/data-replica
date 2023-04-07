select
    to_char(org.FIRST_PAYMENT_DATE, 'YYYY-MM') first_payment_date_per_org,
    to_char(fr.revenue_date, 'YYYY-MM') revenue_month,
    datediff('months', org.FIRST_PAYMENT_DATE::date, fr.revenue_date::date) as months_diff,
    round(sum(iff(IS_NEW_COMPANY = true, fr.REVENUE_IN_USD, 0))) new_revenue,
    round(sum(fr.REVENUE_IN_USD) - sum(iff(IS_NEW_COMPANY = true, fr.REVENUE_IN_USD, 0))) as existing_revenue,
    round(sum(fr.REVENUE_IN_USD)) total_revenue
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = fr.ORGANIZATION_ID
where fr.revenue_date >= org.FIRST_PAYMENT_DATE
group by 1,2,3
order by 1,2,3;


-- per tier
select to_char(org.FIRST_PAYMENT_DATE, 'YYYY-MM') first_payment_date_per_org,
       org.CS_CUSTOMER_TIER, org.COMPANY_SEGMENT,
       to_char(ch.ANALYSED_MONTH, 'YYYY-MM') CHURN_MTH,
       datediff('months', org.FIRST_PAYMENT_DATE::date, ch.ANALYSED_MONTH::date) as months_diff,
       round(sum(CHURNED_MRR_V2)) CHURNED_MRR_V2
from ANALYTICS.DBT_SUCCESS.CHURN_AND_RETENTION_2MTH_ORG_LEVEL ch
join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = ch.ORGANIZATION_ID
where ANALYSED_MONTH >= org.FIRST_PAYMENT_DATE
and CHURNED_MRR_V2 < 0
group by 1,2,3,4,5
order by 1,2,3,4;


-- per segment
select to_char(org.FIRST_PAYMENT_DATE, 'YYYY-MM') first_payment_date_per_org,
       org.COMPANY_SEGMENT,
       to_char(ch.ANALYSED_MONTH, 'YYYY-MM') CHURN_MTH,
       datediff('months', org.FIRST_PAYMENT_DATE::date, ch.ANALYSED_MONTH::date) as months_diff,
       round(sum(CHURNED_MRR_V2)) CHURNED_MRR_V2
from ANALYTICS.DBT_SUCCESS.CHURN_AND_RETENTION_2MTH_ORG_LEVEL ch
join ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org on org.ORGANIZATION_ID = ch.ORGANIZATION_ID
where ANALYSED_MONTH >= org.FIRST_PAYMENT_DATE
and CHURNED_MRR_V2 < 0
group by 1,2,3,4
order by 1,2,3,4;