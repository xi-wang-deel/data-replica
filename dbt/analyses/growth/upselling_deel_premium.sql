{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

with events_premium as (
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
        (event_name = 'App - Click - Upselling - Show me' and parameter_slide_name = 'deel-premium')
        and heap_domain = 'app.deel.com' -- only prod events
),

premium_contracts as (
    select
    -- it is checking for every click for every contract
        ep.event_name,
        ep.heap_event_id,
        ep.event_timestamp,
        ep.parameter_slide_name,
        ep.global_parameter_user_id,
        ep.global_parameter_profile_id,
        ep.global_parameter_account,
        ep.heap_domain,
        dep.contract_id,
        dep.assessment,
        dep.plan,
        dep.deel_premium_activated_at,
        case when datediff(min, ep.event_timestamp, dep.deel_premium_activated_at) <= 43200 and datediff(min, ep.event_timestamp, dep.deel_premium_activated_at) >= -30 then dep.contract_id end as premium_contract_after_click -- conversion has to be 30 days after the click
    from events_premium as ep
        left join {{ ref('dim_profile') }} as dp
            on ep.global_parameter_user_id = dp.user_id
        left join {{ ref('fact_contracts') }} as fc
            on dp.profile_id = fc.client_profile_id
        left join {{ ref('deel_premium') }} as dep
            on fc.contract_id = dep.contract_id
    where premium_contract_after_click is not null
),

converted_contracts as (  -- only contracts within 30 days conversion
    select
        contract_id,
        min(deel_premium_activated_at)::date as conversion_date
    from premium_contracts
    group by 1

),

total_events as (
    select
        date_trunc(day, event_timestamp)::date as event_date,
        count(distinct heap_event_id) as total_events
    from events_premium
    group by 1
),

final_converted_contracts as ( -- the date is the minimum date of each converted contract - so we can count each contract only once, nevertheless how many clicks it had on the banner
    select
        conversion_date,
        count(distinct contract_id) as converted_contracts
    from converted_contracts
    group by 1
),

revenue_attribution_pre as (
    select distinct
        pc.contract_id,
        fr.transaction_id,
        fr.revenue_date,
        fr.revenue_in_usd
    from premium_contracts as pc
        left join {{ ref('fact_revenues') }} as fr on pc.contract_id = fr.contract_id and pc.premium_contract_after_click is not null
        left join {{ ref('dim_revenue_stream') }} as drs on fr.revenue_stream_id = drs.revenue_stream_id
    where drs.revenue_stream = 'deelPremium'
),

attributed_revenue as (
    select
        revenue_date,
        sum(revenue_in_usd) as revenue_in_usd
    from revenue_attribution_pre
    group by 1
),

getting_all_dates as ( -- getting all dates available for the 3 metrics, as if we get only one of them, one date might be missing for the other 2 and all the data for this day will be missed
    select distinct coalesce(te.event_date, cc.conversion_date, ar.revenue_date) as date
    from total_events as te
        full outer join final_converted_contracts as cc on te.event_date = cc.conversion_date
        full outer join attributed_revenue as ar on te.event_date = ar.revenue_date
)

select -- for each available date we get events, converted contractors, deel advance revenue from the converted contractors
    gad.date,
    te.total_events,
    cc.converted_contracts,
    ar.revenue_in_usd
from getting_all_dates as gad
    left join total_events as te on gad.date = te.event_date
    left join final_converted_contracts as cc on gad.date = cc.conversion_date
    left join attributed_revenue as ar on gad.date = ar.revenue_date
where gad.date is not null
