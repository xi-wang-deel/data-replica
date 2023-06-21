with input as (
    select fr.ORGANIZATION_ID,
           round(sum(case when to_char(REVENUE_DATE, 'YYYY-MM') in ('2022-12') then ARR_IN_USD end)) arr_start,
           round(sum(case when to_char(REVENUE_DATE, 'YYYY-MM') in ('2023-01') then ARR_IN_USD end)) arr_1,
           round(sum(case when to_char(REVENUE_DATE, 'YYYY-MM') in ('2023-02') then ARR_IN_USD end)) arr_2,
           round(sum(case when to_char(REVENUE_DATE, 'YYYY-MM') in ('2023-03') then ARR_IN_USD end)) arr_end
    from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
    where to_char(REVENUE_DATE, 'YYYY-MM') in ('2022-12', '2023-01', '2023-02', '2023-03')
    group by 1
    order by 1 desc
)

select '1) Start', ''||round(sum(arr_start)/1000) as val from input
union all

select '2) New business', '+'||round((sum(arr_end) + sum(arr_2) + sum(arr_1))/1000) from input
where arr_start is null and coalesce(arr_end, arr_2, arr_1) is not null
or (arr_start is null and arr_1 is null and arr_2 is not null)
or (arr_1 is null and arr_2 is null and arr_end is not null)

union all
select '3) Net expansion', '+'||round((sum(coalesce(arr_end, arr_2, arr_1)) - sum(arr_start))/1000) from input
where arr_start != coalesce(arr_end, arr_2, arr_1) and arr_2 is not null and arr_end is not null

union all
select '9) End', ''||round(sum(arr_end)/1000) from input;

/* Checks:
- Start value has to be the same as ARR from the last month from the previous 2nd quarter
- End value has to be the same as ARR from the last month from the previous quarter

Provide to Noaa / Shuo all these values + MRR churn from churn dashboard: https://deel.cloud.looker.com/dashboards/1107?Grouping=none&Date+Grouping=month&Analysed+Period=14+month+ago+for+14+month&CSM+Name=&CSM+Tier=&Organization+Segment=&Organization+Name=&Contract+Country=&Contract+Type+Group=&Organization+Size=&Onboarding+Manager+Name=&Organization+Region=&Main+POC+Territory=&Industry=&Organization+Country=&Account+Owner+-+Sales+Lead=&Source=&CS+Manager+Name=&Churned+Addressable=
 */