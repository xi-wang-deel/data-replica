{{ config({
    "schema": "attribution",
    "tags": ["attribution_model"],
    "materialized": "table",
}) }}

with unioned as (
    select
        date_trunc('day', period::timestamp) as period,
        channel_group,
        channel,
        campaign,
        'not-available' as company_size,
        false as has_hr_demo,
        sum(weight) as occurences,
        'attribution_uniques' as category
    from {{ ref('attribution_uniques') }}
    group by 1,2,3,4,5,6
    union all
    select
        date_trunc('day', period::timestamp) as period,
        channel_group,
        channel,
        campaign,
        coalesce(company_size, 'not-available') as company_size,
        has_hr_demo,
        sum(weight) as occurences,
        'attribution_object_created' as category
    from {{ ref('attribution_object_created') }}
    group by 1,2,3,4,5,6
    union all
    select
        date_trunc('day', period::timestamp) as period,
        channel_group,
        channel,
        campaign,
        coalesce(company_size, 'not-available') as company_size,
        has_hr_demo,
        sum(weight) as occurences,
        'attribution_demo_booked' as category
    from {{ ref('attribution_demo_booked') }}
    group by 1,2,3,4,5,6
    union all
    select
        date_trunc('day', period::timestamp) as period,
        channel_group,
        channel,
        campaign,
        coalesce(company_size, 'not-available') as company_size,
        has_hr_demo,
        sum(weight) as occurences,
        'attribution_demo_completed' as category
    from {{ ref('attribution_demo_completed') }}
    group by 1,2,3,4,5,6
    union all
    select
        date_trunc('day', period::timestamp) as period,
        channel_group,
        channel,
        campaign,
        coalesce(company_size, 'not-available') as company_size,
        has_hr_demo,
        sum(weight) as occurences,
        'attribution_converted_to_opp' as category
    from {{ ref('attribution_converted_to_opp') }}
    group by 1,2,3,4,5,6
    union all
    select
        date_trunc('day', period::timestamp) as period,
        channel_group,
        channel,
        campaign,
        coalesce(company_size, 'not-available') as company_size,
        has_hr_demo,
        sum(weight) as occurences,
        'attribution_opp_closed_won' as category
    from {{ ref('attribution_opp_closed_won') }}
    group by 1,2,3,4,5,6
)

select *
from unioned
