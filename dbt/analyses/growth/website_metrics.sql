{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"],
    enabled = False
) }}

{% set website_events_session_date_since = '2022-07-01' %} -- the date we have in Heap for the demos is from 07.2022, so all we are adjusting all the other data to it

with first_sessions as (
    select
        heap_user_id,
        heap_session_id,
        heap_session_time,
        landing_page
    from {{ ref('base_sessions') }}
    qualify row_number() over (partition by heap_user_id order by heap_session_time) = 1
    order by 1, 3
),

initial_session_per_user as (
    select heap_user_id
    from first_sessions
    where
        landing_page ilike '%www.deel.com/%'
        and landing_page not ilike '%blog%'
        and landing_page not ilike '%www.deel.com/inbound-general%'
        and landing_page not ilike '%partners%'
),

sessions_per_initial_landing_page as (
    select
        date_trunc(month, bs.heap_session_time)::date as session_date,
        count(distinct bs.heap_user_id) as unique_users_with_sessions
    from initial_session_per_user as ses
        left join {{ ref('base_sessions') }} as bs
            on ses.heap_user_id = bs.heap_user_id
    where session_date >= '{{ website_events_session_date_since }}'
    group by 1
    order by 1
),

demo_events_per_initial_landing_page as (
    select
        date_trunc(month, e.heap_session_timestamp)::date as event_date,
        count(distinct e.heap_user_id) as unique_users_with_demo_event
    from initial_session_per_user as ses
        left join {{ ref('events') }} as e
            on ses.heap_user_id = e.heap_user_id
    where
        event_date >= '{{ website_events_session_date_since }}'
        and e.event_name = 'Web - Submit - Request a demo - Book a call'
    group by 1
    order by 1
),

pageviews_per_session_sessions as (
    select
        date_trunc(month, heap_session_timestamp)::date as session_date,
        count(distinct heap_session_id) as count_sessions
    from {{ ref('pageviews') }}
    where
        session_date >= '{{ website_events_session_date_since }}'
        and (heap_landing_page like '%www.deel.com/%' or heap_landing_page like '%www.letsdeel.com/%')
    group by 1
    order by 1
),

pageviews_per_session_pageviews as (
    select
        date_trunc(month, pageview_timestamp)::date as pageview_date,
        count(distinct heap_event_id) as count_pageviews
    from {{ ref('pageviews') }}
    where
        pageview_date >= '{{ website_events_session_date_since }}'
        and (heap_domain like '%www.deel.com%' or heap_domain like '%www.letsdeel.com%')
    group by 1
    order by 1
)

select distinct
    date_trunc(month, dd.date) as date,
    de.unique_users_with_demo_event as initial_landing_page_demos,
    ss.unique_users_with_sessions as initial_landing_page_sessions,
    ses.count_sessions as total_core_sessions,
    sep.count_pageviews as total_core_pageviews
from analytics.utils.dim_date as dd
    left join demo_events_per_initial_landing_page as de on de.event_date = date_trunc(month, dd.date)
    left join sessions_per_initial_landing_page as ss on ss.session_date = date_trunc(month, dd.date)
    left join pageviews_per_session_sessions as ses on ses.session_date = date_trunc(month, dd.date)
    left join pageviews_per_session_pageviews as sep on sep.pageview_date = date_trunc(month, dd.date)
where
    initial_landing_page_demos is not null
    or initial_landing_page_sessions is not null
    or total_core_sessions is not null
    or total_core_pageviews is not null
order by 1
