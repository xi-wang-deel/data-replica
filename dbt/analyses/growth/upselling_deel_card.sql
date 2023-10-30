{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

with events_upselling_deel_card as (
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
        (event_name = 'App - Click - Upselling - Show me' and parameter_slide_name = 'deel-card')
        and (heap_domain = 'app.deel.com' or heap_domain like '%deel.team%') -- getting only production events
),

deel_card_converted as (
    select
        dc.global_parameter_profile_id,
        dc.event_name,
        dc.event_timestamp,
        cu.contractor_id as card_contractor_profile_id,
        dic.created_at as card_created_at, -- the created timestamp and requested timestamp are the same (dev told us)
        datediff(min, dc.event_timestamp, dic.created_at) as mins,
        case
            when
                datediff(min, dc.event_timestamp, dic.created_at) > 0 and datediff(min, dc.event_timestamp, dic.created_at) <= 43200
                then '30 days'
            else 'more than 30 days'
        end as day_diff
    from events_upselling_deel_card as dc
        inner join {{ ref('dim_card_user') }} as cu on dc.global_parameter_profile_id = cu.contractor_id
        left join {{ ref('dim_card') }} as dic on cu.card_user_id = dic.card_user_id
    where day_diff = '30 days' -- only the conversions within 30 days after a click
),

converted_contractors as (  -- only contractors within 30 days conversion and the minimum date for each contractor as we will attribute all the revenue after the first conversion
    select
        card_contractor_profile_id,
        min(card_created_at) as converted_date
    from deel_card_converted
),

total_events as (
    select
        date_trunc(day, event_timestamp)::date as event_date,
        count(distinct heap_event_id) as total_events
    from events_upselling_deel_card
    group by 1
),

final_converted_contractors as (
    select
        date_trunc(day, card_created_at)::date as conversion_date,
        count(distinct card_contractor_profile_id) as converted_contractors
    from deel_card_converted
    where day_diff = '30 days'
    group by 1
),

attributed_revenue as (
    select
        date_trunc(day, fr.revenue_date) as revenue_date,
        sum(fr.revenue_in_usd) as revenue_in_usd
    from converted_contractors as r
        left join {{ ref('fact_revenues') }} as fr
            on
                r.card_contractor_profile_id = fr.profile_id
                and fr.revenue_stream_id in (2, 3, 4, 13, 14)
                and fr.revenue_date::date >= r.converted_date::date
    group by 1
),

getting_all_dates as ( -- getting all dates available for the 3 metrics, as if we get only one of them, one date might be missing for the other 2 and all the data for this day will be missed
    select distinct coalesce(te.event_date, cc.conversion_date, ar.revenue_date) as date
    from total_events as te
        full outer join final_converted_contractors as cc on te.event_date = cc.conversion_date
        full outer join attributed_revenue as ar on te.event_date = ar.revenue_date
)

select -- for each available date we get events, converted contractors, deel advance revenue from the converted contractors
    gad.date,
    te.total_events,
    cc.converted_contractors,
    ar.revenue_in_usd
from getting_all_dates as gad
    left join total_events as te on gad.date = te.event_date
    left join final_converted_contractors as cc on gad.date = cc.conversion_date
    left join attributed_revenue as ar on gad.date = ar.revenue_date
where gad.date is not null
