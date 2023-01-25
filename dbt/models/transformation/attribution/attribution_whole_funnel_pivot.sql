{{ config({
    "schema": "attribution",
    "tags": ["attribution_model"],
    "materialized": "table",
}) }}

select
    period,
    channel_group,
    channel,
    campaign,
    company_size,
    sum(case when category = 'attribution_uniques' then occurences else 0 end) as attribution_uniques,
    sum(case when category = 'attribution_object_created' then occurences else 0 end) as attribution_object_created,
    sum(case when category = 'attribution_demo_booked' then occurences else 0 end) as attribution_demo_booked,
    sum(case when category = 'attribution_demo_completed' then occurences else 0 end) as attribution_demo_completed,
    sum(case when category = 'attribution_converted_to_opp' then occurences else 0 end) as attribution_converted_to_opp,
    sum(case when category = 'attribution_opp_closed_won' then occurences else 0 end) as attribution_opp_closed_won
from {{ ref('attribution_whole_funnel') }}
group by 1,2,3,4,5