{{config(
    tags = ["attribution_model"]
)}}

select
    date_trunc('day',lead_created_date) as day,
    sum(demo_booked) as demo_booked,
    sum(case when is_heap_joined = 1 then demo_booked end) as demo_booked_heap,
    sum(case when is_heap_joined = 1 then demo_booked end) * 1.0 / nullif(sum(demo_booked),0) as diff

--from dev_analytics.dbt_marketing.fact_inbound_leads
from {{ref('fact_inbound_leads')}}
where date_trunc('day',lead_created_date) = current_date - interval '1 days'
    and lead_source = 'Inbound-Deel website'
group by 1
having diff < 0.6
order by 1 desc