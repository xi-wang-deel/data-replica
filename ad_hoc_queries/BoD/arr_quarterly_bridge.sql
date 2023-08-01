/*
 Channel: #deel-boarddeck
 File description: every BoD (Board of directors) meeting Alex presents ARR quarterly bridget,
 so how we started quarter, how it changed, and how we ended the quarter.

 The graph has few items:
 1. Q2 start
 2. New business
 3. Upsell + downsell
 4. Churn
 5. Subtotal

 Calculation: 1+2+3-4 = 5

 The goal of this file is to prove all the numbers for that chart, in order to share with Rachid / Shuo on the slack channel.

 Instruction:
 - change months in lines 25-33 to months that you wanna analyse (Q2'2023 in this case)
 - Share the following numbers with Rachid:
    - For '1. Q2 start' use: 1) Start - directly from the query. But check if it's the same as value in ARR graph in this dashboard: https://deel.cloud.looker.com/dashboards/5?Revenue+Stream=&Revenue+Category=&Company+Name=&Company+Size=&Account+Owner=&CSM=&Account+Owner+-+Sales+Lead=&Account+Owner+-+Team=&New+Company+%28y%2Fn%29=&Account+Name=&Is+Fake+Account+%28Yes+%2F+No%29=&Org+Region=&Org+Subregion=&Org+Country=&Is+New+Contract+%28Yes+%2F+No%29=&Is+Saas+%28Yes+%2F+No%29=&Is+Mrr+%28Yes+%2F+No%29=&Account+Owner+-+Region=&Account+Owner+-+Subregion=&Recognition+Type=finance%5E_recognition&Date+filter=12+month&Status=&Company+Segment=&Modification+Category=&Account+Owner+-+Role=&Account+Owner+-+Seniority+Level=&Account+Owner+-+Is+Manager+%28Yes+%2F+No%29=&Account+Owner+-+Region+Tier=&Account+Owner+-+Deel+Department=&Account+Owner+-+Country=&Account+Owner+-+Segment=&Account+Owner+-+Products=
    - For '2. New business' use: 2) New business - directly from the query
    - For '4. Churn' use: 4 Churn (logo churn) directly from the query
    - For '5. Subtotal' use 9) End directly from the query. But check if it's the same as value in ARR graph in this dashboard: https://deel.cloud.looker.com/dashboards/5?Revenue+Stream=&Revenue+Category=&Company+Name=&Company+Size=&Account+Owner=&CSM=&Account+Owner+-+Sales+Lead=&Account+Owner+-+Team=&New+Company+%28y%2Fn%29=&Account+Name=&Is+Fake+Account+%28Yes+%2F+No%29=&Org+Region=&Org+Subregion=&Org+Country=&Is+New+Contract+%28Yes+%2F+No%29=&Is+Saas+%28Yes+%2F+No%29=&Is+Mrr+%28Yes+%2F+No%29=&Account+Owner+-+Region=&Account+Owner+-+Subregion=&Recognition+Type=finance%5E_recognition&Date+filter=12+month&Status=&Company+Segment=&Modification+Category=&Account+Owner+-+Role=&Account+Owner+-+Seniority+Level=&Account+Owner+-+Is+Manager+%28Yes+%2F+No%29=&Account+Owner+-+Region+Tier=&Account+Owner+-+Deel+Department=&Account+Owner+-+Country=&Account+Owner+-+Segment=&Account+Owner+-+Products=
    - FOr '3. Upsell + downsell' calculate it as the last item using previous components: 3 = 5-1-2+4

 Example based on Q2'23:
 - Q2 start "1) Start": 340M
 - New business "2) New business": +41M
 - Churn: 384k
 - Subtotal: "9) End": 364M

 - Upsell + downsell "3) Net expansion": -16.61M = 364 - 340 - 41 + 0.382
 Note! This was calculated as of 12/07/2023, when June'23 is wasn't complete yet, wthout full Contractors saas + paygrop.
 With these 2 missing items, upsell + downsell won't be negative - will be probably +10/+20M
 */

with input as (
    select fr.ORGANIZATION_ID,
           round(sum(case when to_char(REVENUE_DATE, 'YYYY-MM') in ('2023-03') then ARR_IN_USD end)) arr_start,
           round(sum(case when to_char(REVENUE_DATE, 'YYYY-MM') in ('2023-04') then ARR_IN_USD end)) arr_1,
           round(sum(case when to_char(REVENUE_DATE, 'YYYY-MM') in ('2023-05') then ARR_IN_USD end)) arr_2,
           round(sum(case when to_char(REVENUE_DATE, 'YYYY-MM') in ('2023-06') then ARR_IN_USD end)) arr_end
    from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
    where to_char(REVENUE_DATE, 'YYYY-MM') in ('2023-03', '2023-04', '2023-05', '2023-06')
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
select '4) Churn (logo churn)', round(sum(cr.MRR_NO_PAYMENT)/1000)
from ANALYTICS.DBT_SUCCESS.CHURN_AND_RETENTION cr
where to_char(cr.ANALYSED_MONTH, 'YYYY-MM') in ('2023-04', '2023-05', '2023-06')
and cr.ORGANIZATION_ACTIVITY_TYPE = 'churn'

union all
select '5) End', ''||round(sum(arr_end)/1000) from input;

