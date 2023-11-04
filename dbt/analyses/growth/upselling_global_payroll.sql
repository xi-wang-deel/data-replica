{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

with events_banner_global_payroll as (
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
        (event_name = 'App - Click - Banner - Learn more' and parameter_slide_name = 'Global Payroll')
        and (heap_domain = 'app.deel.com' or heap_domain like '%deel.team%') -- getting only production events
),

global_payroll_converted as (
    select
        gp.*,
        fc.client_profile_id,
        fc.contract_id,
        fc.contract_type,
        fc.created_at as contract_created_at,
        fc.organization_id,
        datediff(min, gp.event_timestamp, contract_created_at) as mins,
        case
            when
                datediff(min, gp.event_timestamp, contract_created_at) >= 0 and datediff(min, gp.event_timestamp, contract_created_at) <= 43200
                then '30 days'
            else 'more than 30 days'
        end as day_diff
    from events_banner_global_payroll as gp
        left join {{ ref('fact_contracts') }} as fc
            on gp.global_parameter_profile_id = fc.client_profile_id and fc.contract_type in ('global_payroll', 'gp_client_agreement')
    where day_diff = '30 days' -- only the conversions within 30 days after a click
),

converted_contracts as (  -- only orgs within 30 days conversion and the minimum date for each org's first converted contract as we will attribute all the revenue after the first conversion
    select
        contract_id,
        min(contract_created_at)::date as conversion_date
    from global_payroll_converted
    group by 1
),

total_events as (
    select
        date_trunc(day, event_timestamp)::date as event_date,
        count(distinct heap_event_id) as total_events
    from events_banner_global_payroll
    group by 1
),

final_converted_contracts as ( -- the date is the minimum date of each converted contract - so we can count each contract only once, nevertheless how many clicks it had on the banner
    select
        conversion_date,
        count(distinct contract_id) as converted_contracts
    from converted_contracts
    group by 1
),

-- have to check if Global payroll revenue is based on Contract or Organization level.
attributed_revenue as ( -- revenue is attributed on org level in the fact_revenue table - there is no contract_id for this revenue stream
    select
        date_trunc(day, fr.revenue_date) as revenue_date,
        sum(fr.revenue_in_usd) as revenue_in_usd
    from converted_contracts as r
        left join {{ ref('fact_revenues') }} as fr
            on r.contract_id = fr.contract_id
        left join {{ ref('dim_revenue_stream') }} as drs
            on fr.revenue_stream_id = drs.revenue_stream_id
    where
        drs.revenue_category = 'Global payroll'
        and fr.revenue_date::date >= r.conversion_date::date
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
