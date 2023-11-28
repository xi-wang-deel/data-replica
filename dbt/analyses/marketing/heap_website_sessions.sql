{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily", "marketing"],
    enabled = False
) }}

with base as (
    select
        heap_session_time::date as session_date,
        case
            when landing_page ilike '%deel%' then 'deel'
            else split_part(landing_page, '/', 1)
        end as domain,
        case
            when country = 'Republic of Moldova' then 'Moldova, Republic of'
            when country = 'Bonaire, Sint Eustatius, and Saba' then 'Bonaire, Sint Eustatius and Saba'
            when country = 'Falkland Islands' then 'Falkland Islands (Malvinas)'
            when country = 'Sint Maarten' then 'Sint Maarten (Dutch part)'
            when country = 'Palestine' then 'Palestine, State of'
            when country = 'U.S. Virgin Islands' then 'Virgin Islands, U.S.'
            when country = 'Taiwan' then 'Taiwan, Province of China'
            when country = 'Principality of Monaco' then 'Monaco'
            when country = 'Moldova' then 'Moldova, Republic of'
            when country = 'Brunei' then 'Brunei Darussalam'
            when country = 'Saint Martin' then 'Saint Martin (French part)'
            when country = 'DR Congo' then 'Congo'
            when country = 'Hashemite Kingdom of Jordan' then 'Jordan'
            when country = 'Bolivia' then 'Bolivia, Plurinational State of'
            when country = 'St Kitts and Nevis' then 'Saint Kitts and Nevis'
            when country = 'St Vincent and Grenadines' then 'Saint Vincent and the Grenadines'
            when country = 'Vatican City' then 'Holy See (Vatican City State)'
            when country = 'Iran' then 'Iran, Islamic Republic of'
            when country = 'Venezuela' then 'Venezuela, Bolivarian Republic of'
            when country = 'Syria' then 'Syrian Arab Republic'
            when country = 'Federated States of Micronesia' then 'Micronesia, Federated States of'
            when country = 'Congo Republic' then 'Congo'
            when country = 'Republic of Lithuania' then 'Lithuania'
            when country = 'Vietnam' then 'Viet Nam'
            when country = 'Åland' then 'Åland Islands'
            when country = 'Russia' then 'Russian Federation'
            when country = 'Tanzania' then 'Tanzania, United Republic of'
            when country = 'British Virgin Islands' then 'Virgin Islands, British'
            when country = 'East Timor' then 'Timor-Leste'
            else country
        end as country,
        split_part(landing_page, '/', 2) as destination_url,
        channel_group,
        channel,
        iff(utm_source = '', null, utm_source) as source, --utm_source = 'gated_assets' for DR-2859
        iff(utm_medium = '', null, utm_medium) as medium, --utm_medium = 'pdf' for DR-2859
        iff(utm_campaign = '', null, utm_campaign) as campaign,
        count(heap_session_id) as session,
        count(heap_user_id) as visitor,
        count(distinct heap_user_id) as unique_visitor
    from --transformation.dbt_heap.base_sessions
        {{ ref('base_sessions') }}
    where channel != 'internal_deel_testing'
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9
)

select
    b.{{ dbt_utils.generate_surrogate_key(['b.session_date', 'b.domain', 'b.country', 'b.destination_url', 'b.channel_group',
        'b.channel', 'b.source', 'b.medium', 'b.campaign']) }}
        as pk,
    b.session_date,
    b.domain,
    b.country,
    b.destination_url,
    b.channel_group,
    b.channel,
    b.source,
    b.medium,
    b.campaign,
    sum(b.session) as session,
    sum(b.visitor) as visitor,
    sum(b.unique_visitor) as unique_visitor
from base as b
group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
