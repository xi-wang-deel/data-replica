{{ config({
    "schema": "attribution",
    "tags": ["attribution_model"],
    "materialized": "table",
  }) }}

with unioned as (
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_uniques' as category
    from {{ ref('attribution_uniques') }}
    group by 1,2,3,4
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_leads' as category
    from {{ ref('attribution_leads') }}
    group by 1,2,3,4
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_demo_booked' as category
    from {{ ref('attribution_demo_booked') }}
    group by 1,2,3,4
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_demo_completed' as category
    from {{ ref('attribution_demo_completed') }}
    group by 1,2,3,4
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_sqo' as category
    from {{ ref('attribution_sqo') }}
    group by 1,2,3,4
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_closed_won' as category
    from {{ ref('attribution_closed') }}
    group by 1,2,3,4
)

select *
from unioned