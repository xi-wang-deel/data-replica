{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with leads_data as (
    select *
    --from DEV_ANALYTICS.DBT_MARKETING.FACT_INBOUND_LEADS_ATTRIBUTION
    from {{ ref('fact_inbound_leads_attribution') }}
),

unioned as (
    select
        date_trunc('day', lead_created_date) as date,
        lead_country_code,
        no_of_contractors,
        channel,
        campaign,
        ad,
        lead_owner,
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
        lead_owner,
        'demos_booked' as category,
        sum(demo_booked) as demos_booked
    from leads_data
    where demo_booked > 0
    group by 1, 2, 3, 4, 5, 6, 7
    union all
    select
        date_trunc('day', coalesce(first_demo_date,lead_created_date)) as date,
        lead_country_code,
        no_of_contractors,
        channel,
        campaign,
        ad,
        lead_owner,
        'demos_completed' as category,
        sum(demo_completed) as demos_completed
    from leads_data
    where demo_completed > 0
    group by 1, 2, 3, 4, 5, 6, 7
    union all
    select
        date_trunc('day', converted_date) as date,
        lead_country_code,
        no_of_contractors,
        channel,
        campaign,
        ad,
        lead_owner,
        'demos_converted' as category,
        sum(demo_converted) as demos_converted
     from leads_data
    where demo_converted > 0
    group by 1, 2, 3, 4, 5, 6, 7
)

 -- pivoted
 select
    unioned.date,
    unioned.lead_country_code,
    unioned.no_of_contractors,
    unioned.channel,
    unioned.campaign,
    unioned.ad,
    unioned.lead_owner,
    coalesce(sum(case when unioned.category = 'demo_forms_submitted' then unioned.occurences end),0) as demo_forms_submitted,
    coalesce(sum(case when unioned.category = 'demos_booked' then unioned.occurences end),0) as demos_booked,
    coalesce(sum(case when unioned.category = 'demos_completed' then unioned.occurences end),0) as demos_completed,
    coalesce(sum(case when unioned.category = 'demos_converted' then unioned.occurences end),0) as demos_converted
from unioned
group by 1,2,3,4,5,6,7
order by 1 desc

