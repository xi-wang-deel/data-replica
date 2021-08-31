{{config(
    tags = ["attribution_model"]
)}}

select
    date_trunc('day',sf_lead_created_date) as day,
    sum(demo_form_submitted) as demo_form_submitted,
    sum(demo_booked) as demo_booked,
    sum(demo_booked) * 1.0 / sum(demo_form_submitted) as diff
--from dev_analytics.dbt_marketing.fact_inbound_leads
from {{ref('fact_inbound_leads')}}
where date_trunc('day',sf_lead_created_date) = current_date - interval '1 days'
group by 1
having diff < 0.7
order by 1 desc

