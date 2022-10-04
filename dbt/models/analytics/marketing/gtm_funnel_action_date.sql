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
        campaign_region,
        tier,
        no_of_contractors,
        channel,
        campaign,
        ad,
        lead_owner,
        'demo_form_submitted' as category,
        sum(demo_form_submitted) as occurences
    from leads_data
    where demo_form_submitted > 0
    group by 1,2,3,4,5,6,7,8,9
    union all
    select
        date_trunc('day', lead_created_date) as date,
        lead_country_code,
        campaign_region,
        tier,
        no_of_contractors,
        channel,
        campaign,
        ad,
        lead_owner,
        'demo_booked' as category,
        sum(demo_booked) as demos_booked
    from leads_data
    where demo_booked > 0
    group by 1,2,3,4,5,6,7,8,9
    union all
    select
        date_trunc('day', coalesce(first_demo_date,lead_created_date)) as date,
        lead_country_code,
        campaign_region,
        tier,
        no_of_contractors,
        channel,
        campaign,
        ad,
        lead_owner,
        'demo_completed' as category,
        sum(demo_completed) as demos_completed
    from leads_data
    where demo_completed > 0
    group by 1,2,3,4,5,6,7,8,9
    union all
    select
        date_trunc('day', converted_date) as date,
        lead_country_code,
        campaign_region,
        tier,
        no_of_contractors,
        channel,
        campaign,
        ad,
        lead_owner,
        'demo_converted' as category,
        sum(demo_converted) as demos_converted
     from leads_data
    where demo_converted > 0
    group by 1,2,3,4,5,6,7,8,9
),

pivoted as (
 select
    u.date,
    u.lead_country_code,
    u.campaign_region,
    u.tier,
    u.no_of_contractors,
    u.channel,
    u.campaign,
    u.ad,
    u.lead_owner,
    coalesce(sum(case when u.category = 'demo_form_submitted' then u.occurences end),0) as demo_form_submitted,
    coalesce(sum(case when u.category = 'demo_booked' then u.occurences end),0) as demo_booked,
    coalesce(sum(case when u.category = 'demo_completed' then u.occurences end),0) as demo_completed,
    coalesce(sum(case when u.category = 'demo_converted' then u.occurences end),0) as demo_converted
from unioned u
group by 1,2,3,4,5,6,7,8,9
)

select
    {{ dbt_utils.surrogate_key(['u.date', 'u.lead_country_code', 'u.no_of_contractors', 'u.channel', 'u.campaign', 'u.ad', 'u.lead_owner']) }} as pk,
    u.date,
    u.lead_country_code,
    u.campaign_region,
    u.tier,
    u.no_of_contractors,
    u.channel,
    u.campaign,
    u.ad,
    u.lead_owner,
    sum(demo_form_submitted) as demo_form_submitted,
    sum(demo_booked) as demo_booked,
    sum(demo_completed) as demo_completed,
    sum(demo_converted) as demo_converted
from pivoted u
group by 1,2,3,4,5,6,7,8,9,10

