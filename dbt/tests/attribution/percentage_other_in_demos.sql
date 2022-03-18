{{ config(
    tags = ["attribution_model"]
) }}

select
    period,
    sum(attribution_demo_booked) as all_demos,
    sum(case when channel = 'other' then attribution_demo_booked end) as other_demos,
    sum(case when channel = 'other' then attribution_demo_booked end) * 1.0 /
    nullif(sum(attribution_demo_booked), 0) as percentage
from
    {{ ref('attribution_whole_funnel_pivot') }}
where period = current_date - interval '1 days'
group by 1
having percentage > 0.6
order by 1
desc
