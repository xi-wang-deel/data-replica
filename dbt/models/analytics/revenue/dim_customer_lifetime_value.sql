-- dim_customer_lifetime_value.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"]
) }}

with base_revs as (
    select 
        org.organization_id,
        org.name,
        org.company_size_segment,
        ifnull(org.cs_customer_tier, 'Other') as customer_tier,
        org.first_payment_date,
        org.last_payment_date,
        datediff('day', org.first_payment_date, current_date()) as possible_days,
        datediff('month', org.first_payment_date, org.last_payment_date) as month_tenure,
        floor(month_tenure / 12) * 12 as month_tenure_bucket,
        case 
            when org.is_churn = true then 1
            else 0
        end as churned,
        sum(case when datediff('day', org.first_payment_date, rev.revenue_date) <= 365 then rev.revenue_in_usd else 0 end) as total_usd_12,
        sum(case when datediff('day', org.first_payment_date, rev.revenue_date) <= 730 then rev.revenue_in_usd else 0 end) as total_usd_24,
        sum(case when datediff('day', org.first_payment_date, rev.revenue_date) <= 1095 then rev.revenue_in_usd else 0 end) as total_usd_36,
        sum(rev.revenue_in_usd) as total_usd
    from 
        {{ ref('dim_organization') }} org
        left join {{ ref('fact_revenues') }} rev 
            on org.organization_id = rev.organization_id
    group by 1,2,3,4,5,6,7,8,9,10
    order by 1
),

drilldown_12_months as (
    select
        company_size_segment,
        count(*) as population,
        sum(churned) as churn,
        avg(month_tenure) as avg_months,
        median(month_tenure) as median_months,
        1 - (sum(churned) / count(*)) as not_churn_pct_12,
        avg(total_usd_12) as avg_usd_12,
        median(total_usd_12) as median_usd_12
    from base_revs
    where possible_days >= 365
    group by 1
    having count(*) >= 10
),

drilldown_24_months as (
    select
        company_size_segment,
        1 - (sum(churned) / count(*)) as not_churn_pct_24,
        avg(total_usd_24) as avg_usd_24,
        median(total_usd_24) as median_usd_24
    from base_revs
    where possible_days >= 730
    group by 1
    having count(*) >= 10
),

drilldown_36_months as (
    select
        company_size_segment,
        1 - (sum(churned) / count(*)) as not_churn_pct_36,
        avg(total_usd_36) as avg_usd_36,
        median(total_usd_36) as median_usd_36
    from base_revs
    where possible_days >= 1095
    group by 1
    having count(*) >= 10
)

select
    coalesce(a.company_size_segment, 'No SF Data') as company_size_segment,
    a.population,
    a.churn,
    a.avg_months,
    a.median_months,
    a.not_churn_pct_12,
    a.avg_usd_12,
    a.median_usd_12,
    b.not_churn_pct_24,
    b.avg_usd_24,
    b.median_usd_24,
    (a.avg_usd_12 * (1 - a.not_churn_pct_12)) + 
        (b.avg_usd_24 * a.not_churn_pct_12) as total_after_24,
    c.not_churn_pct_36,
    c.avg_usd_36,
    c.median_usd_36,
    (a.avg_usd_12 * (1 - a.not_churn_pct_12)) + 
        (b.avg_usd_24 * a.not_churn_pct_12 * (1 - b.not_churn_pct_24)) + 
        (c.avg_usd_36 * a.not_churn_pct_12 * b.not_churn_pct_24) as total_after_36
from 
    drilldown_12_months a 
    left join drilldown_24_months b
        on a.company_size_segment = b.company_size_segment
    left join drilldown_36_months c
        on a.company_size_segment = c.company_size_segment
order by 1
