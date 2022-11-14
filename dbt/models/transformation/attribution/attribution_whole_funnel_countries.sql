{{ config({
    "schema": "attribution",
    "tags": ["attribution_model"],
    "materialized": "table",
  }) }}

with unioned as (
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel_group,
        channel,
        campaign,
        'not-available' as company_size,
        sum(weight) as occurences,
        'attribution_uniques' as category
    from {{ ref('attribution_uniques') }}
    group by 1,2,3,4,5
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel_group,
        channel,
        campaign,
        coalesce(company_size, 'not-available') as company_size,
        sum(weight) as occurences,
        'attribution_object_created' as category
    from {{ ref('attribution_object_created') }}
    group by 1,2,3,4,5,6
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel_group,
        channel,
        campaign,
        coalesce(company_size, 'not-available') as company_size,
        sum(weight) as occurences,
        'attribution_demo_booked' as category
    from {{ ref('attribution_demo_booked') }}
    group by 1,2,3,4,5,6
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel_group,
        channel,
        campaign,
        coalesce(company_size, 'not-available') as company_size,
        sum(weight) as occurences,
        'attribution_demo_completed' as category
    from {{ ref('attribution_demo_completed') }}
    group by 1,2,3,4,5,6
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel_group,
        channel,
        campaign,
        coalesce(company_size, 'not-available') as company_size,
        sum(weight) as occurences,
        'attribution_converted_to_opp' as category
    from {{ ref('attribution_converted_to_opp') }}
    group by 1,2,3,4,5,6
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel_group,
        channel,
        campaign,
        coalesce(company_size, 'not-available') as company_size,
        sum(weight) as occurences,
        'attribution_opp_closed_won' as category
    from {{ ref('attribution_opp_closed_won') }}
    group by 1,2,3,4,5,6
    union all
    select
        date_trunc('day',period::timestamp) as period,
        country,
        channel_group,
        channel,
        campaign,
        coalesce(company_size, 'not-available') as company_size,
        sum(weight) as occurences,
        'attribution_revenue' as category
    from {{ ref('attribution_revenue') }}
    group by 1,2,3,4,5,6
)

select
    period,
    case when country = 'Russia' then 'Russian Federation'
        when country = 'Bolivia' then 'Bolivia, Plurinational State of'
        when country = 'Taiwan' then 'Taiwan, Province of China'
        when country = 'South Korea' then 'Korea, Republic of'
        when country = 'Vietnam' then 'Viet Nam'
        when country = 'Venezuela' then 'Venezuela, Bolivarian Republic of'
        when country = 'Palestine' then 'Palestine, State of'
        when country = 'Tanzania' then 'Tanzania, United Republic of'
        when country = 'Moldova' then 'Moldova, Republic of'
        when country = 'St Vincent and Grenadines' then 'Saint Vincent and the Grenadines'
        when country = 'Brunei' then 'Brunei Darussalam'
        when country = 'St Kitts and Nevis' then 'Saint Kitts and Nevis'
        when country = 'Iran' then 'Iran, Islamic Republic of'
        when country = 'Sint Maarten' then 'Sint Maarten (Dutch part)'
        when country = 'DR Congo' then 'Congo'
        when country = 'British Virgin Islands' then 'Virgin Islands, British'
        when country = 'U.S. Virgin Islands' then 'Virgin Islands, U.S.'
        when country = 'Saint Martin' then 'Saint Martin (French part)'
        when country = 'Syria' then 'Syrian Arab Republic'
        when country = 'Federated States of Micronesia' then 'Micronesia, Federated States of'
        else country end as country,
    channel_group,
    channel,
    campaign,
    company_size,
    occurences,
    category
from unioned