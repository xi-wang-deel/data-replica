{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with leads_data as(
    select *
    --from DEV_ANALYTICS.DBT_MARKETING.FACT_INBOUND_LEADS_ATTRIBUTION
    from {{ref('fact_inbound_leads_attribution')}}
),

unioned as (
    select
        date_trunc('day', lead_created_date) as date,
        lead_country_code,
        no_of_contractors,
        channel,
        campaign,
        ad,
        'demo_forms_submitted' as category,
        sum(demo_form_submitted) as occurences
    from leads_data
    where demo_form_submitted > 0
    group by 1, 2, 3, 4, 5, 6, 7
    union all
    select
        date_trunc('day', lead_created_date) as date,
        lead_country_code,
        no_of_contractors,
        channel,
        campaign,
        ad,
        'demos_booked' as category,
        sum(demo_booked) as demos_booked
    from leads_data
    where demo_booked > 0
    group by 1, 2, 3, 4, 5, 6, 7
    union all
    select
        date_trunc('day', first_demo_date) as date,
        lead_country_code,
        no_of_contractors,
        channel,
        campaign,
        ad,
        'demos_completed' as category,
        sum(demo_completed) as demos_completed
    from leads_data
    where demo_completed > 0
    group by 1, 2, 3, 4, 5, 6
    union all
    select
        date_trunc('day', converted_date) as date,
        lead_country_code,
        no_of_contractors,
        channel,
        campaign,
        ad,
        'demos_converted' as category,
        sum(demo_converted) as demos_converted
     from leads_data
    where demo_converted > 0
    group by 1, 2, 3, 4, 5, 6
    order by 1 desc, 7 desc
)
 -- pivoted
 select
    unioned.date,
    unioned.lead_country_code,
    unioned.no_of_contractors,
    unioned.channel,
    unioned.campaign,
    unioned.ad,
    COALESCE(SUM(case when category = 'demo_forms_submitted' then occurences end),0) as demo_forms_submitted,
    COALESCE(SUM(case when category = 'demos_booked' then occurences end),0) as demos_booked,
    COALESCE(SUM(case when category = 'demos_completed' then occurences end),0) as demos_completed,
    COALESCE(SUM(case when category = 'demos_converted' then occurences end),0) as demos_converted
from unioned
group by 1,2,3,4,5,6
order by 1 desc

