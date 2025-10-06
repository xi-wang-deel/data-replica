{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

with events_upselling_deel_advance as (
    select
        event_name,
        event_timestamp,
        heap_event_id,
        parameter_slide_name,
        global_parameter_user_id,
        global_parameter_profile_id,
        global_parameter_account,
        parameter_organization_id,
        heap_domain
    from {{ ref('events') }}
    where
        (event_name = 'App - Click - Upselling - Show me' and parameter_slide_name = 'background-checks')
        and (heap_domain = 'app.deel.com' or heap_domain like '%deel.team%') -- getting only production events
),

background_checks_converted as (
    select
        e.heap_event_id,
        e.event_timestamp,
        bgc.organization_id,
        bgc.background_check_id,
        bgc.created_at,
        datediff(min, e.event_timestamp, bgc.created_at) as mins,
        case
            when datediff(min, e.event_timestamp, bgc.created_at) <= 43200 and datediff(min, e.event_timestamp, bgc.created_at) > 0 then '30 days'
            when datediff(min, e.event_timestamp, bgc.created_at) > 43200 then 'more than 30 days'
        end as day_diff
    from events_upselling_deel_advance as e
        left join {{ ref('fact_background_checks') }} as bgc on e.parameter_organization_id = bgc.organization_id
),

converted_organizations as (
    select
        organization_id,
        min(created_at) as converted_date
    from background_checks_converted
    group by 1
),

total_events as (
    select
        date_trunc(day, event_timestamp)::date as event_date,
        count(distinct heap_event_id) as total_events
    from events_upselling_deel_advance
    group by 1
),

final_converted_organizations as (
    select
        date_trunc(day, created_at)::date as conversion_date,
        count(distinct organization_id) as converted_organizations
    from background_checks_converted
    where day_diff = '30 days'
    group by 1
),

attributed_revenue_1 as ( -- getting the distinct transactions so we dont have duplicates
    select distinct
        r.organization_id,
        fr.transaction_id,
        fr.revenue_date,
        fr.revenue_in_usd
    from converted_organizations as r
        left join {{ ref('fact_revenues') }} as fr
            on
                r.organization_id = fr.organization_id
                and fr.revenue_stream_id = 44
                and fr.revenue_date::date >= r.converted_date::date -- revenue only after the conversion date
),

attributed_revenue as ( -- total revenue for the converted transactions after the conversion date
    select
        date_trunc(day, revenue_date) as revenue_date,
        sum(revenue_in_usd) as revenue_in_usd
    from attributed_revenue_1
    group by 1
),

getting_all_dates as ( -- getting all dates available for the 3 metrics, as if we get only one of them, one date might be missing for the other 2 and all the data for this day will be missed
    select distinct coalesce(te.event_date, cc.conversion_date, ar.revenue_date) as date
    from total_events as te
        full outer join final_converted_organizations as cc on te.event_date = cc.conversion_date
        full outer join attributed_revenue as ar on te.event_date = ar.revenue_date
)

select -- for each available date we get events, converted contractors, deel advance revenue from the converted contractors
    gad.date,
    te.total_events,
    cc.converted_organizations,
    ar.revenue_in_usd
from getting_all_dates as gad
    left join total_events as te on gad.date = te.event_date
    left join final_converted_organizations as cc on gad.date = cc.conversion_date
    left join attributed_revenue as ar on gad.date = ar.revenue_date
where gad.date is not null
