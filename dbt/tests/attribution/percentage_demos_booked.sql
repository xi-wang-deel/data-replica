{{config(
    tags = ["attribution_model"]
)}}

with main as (
    select
        date_trunc('day', lead_created_date) as day,
        sum(demo_form_submitted) as demo_form_submitted,
        sum(demo_booked) as demo_booked,
        sum(demo_booked) * 1.0 / sum(demo_form_submitted) as diff
    --from analytics.dbt_marketing.fact_inbound_leads
    from {{ ref('fact_inbound_leads') }}
    where lead_source = 'Inbound-Deel website'
    group by 1
    order by 1 desc
)

select *
from main
where date_trunc('day',day) = current_date - interval '1 days'
    and ((dayofweek(day) in (1,2,3,4,5) and diff < 0.7)
        or (dayofweek(day) in (0,6) and diff < 0.5))

