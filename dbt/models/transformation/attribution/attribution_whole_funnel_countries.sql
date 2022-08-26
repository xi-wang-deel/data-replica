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
        'attribution_demo_form_submitted' as category
    from {{ ref('attribution_demo_form_submitted') }}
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
        'attribution_demo_converted' as category
    from {{ ref('attribution_demo_converted') }}
    group by 1,2,3,4
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel,
        campaign,
        sum(weight) as occurences,
        'attribution_demo_closed' as category
    from {{ ref('attribution_demo_closed') }}
    group by 1,2,3,4
)

select *
from unioned