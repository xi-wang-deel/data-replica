{{config(
    tags = ["attribution_model"]
)}}

with aggregations as (
    select
        date_trunc('day', lead_created_date) day,
        dayofweek(lead_created_date),
        sum(demo_booked) demos_booked,
        lag(sum(demo_booked), 1) over (order by date_trunc('day', lead_created_date)) inbound_demos_booked_yesterday,
                sum(demo_booked) * 1.0 /
                nullif(lag(sum(demo_booked), 1) over (order by date_trunc('day', lead_created_date)), 0) diff
        --from dev_analytics.dbt_marketing.fact_inbound_leads
        FROM {{ref('fact_inbound_leads')}}
    where
        date_trunc('day', lead_created_date) < current_date
        and lead_source = 'Inbound-Deel website'
        and date_trunc('day', lead_created_date) >= current_date - interval '5 days'
        and dayofweek(lead_created_date) != 6
        and dayofweek(lead_created_date) != 0
    group by 1, 2
    order by day desc
)

select *
from aggregations
where diff < 0.5
