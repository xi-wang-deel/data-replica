{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

with events_upselling_roots as (
    select
        event_name,
        event_timestamp,
        heap_event_id,
        parameter_slide_name,
        global_parameter_user_id,
        global_parameter_profile_id,
        global_parameter_account,
        heap_domain
    from {{ ref('events') }}
    where
        (event_name = 'App - Click - Upselling - Show me' and parameter_slide_name = 'roots-time-off')
        and (heap_domain = 'app.deel.com' or heap_domain like '%deel.team%') -- getting only production events
),

total_events as (
    select
        date_trunc(day, event_timestamp)::date as event_date,
        count(distinct heap_event_id) as total_events
    from events_upselling_roots
    group by 1
),

-- having the same structure as the other upselling tools for when we have the conversion and revenue attribution set up we can add them easily
getting_all_dates as ( -- getting all dates available for the 3 metrics, as if we get only one of them, one date might be missing for the other 2 and all the data for this day will be missed
    select distinct te.event_date as date
    from total_events as te
)

select -- for each available date we get events, converted contractors and revenue
    gad.date,
    te.total_events
from getting_all_dates as gad
    left join total_events as te on gad.date = te.event_date
where gad.date is not null
