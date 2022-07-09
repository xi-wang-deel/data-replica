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
    {{ dbt_utils.surrogate_key(['u.date', 'u.lead_country_code', 'u.no_of_contractors', 'u.channel', 'u.campaign', 'u.ad', 'u.lead_owner']) }} as pk,
    u.date,
    u.lead_country_code,
    u.no_of_contractors,
    u.channel,
    u.campaign,
    u.ad,
    u.lead_owner,
    coalesce(sum(case when u.category = 'demo_forms_submitted' then u.occurences end),0) as demo_forms_submitted,
    coalesce(sum(case when u.category = 'demos_booked' then u.occurences end),0) as demos_booked,
    coalesce(sum(case when u.category = 'demos_completed' then u.occurences end),0) as demos_completed,
    coalesce(sum(case when u.category = 'demos_converted' then u.occurences end),0) as demos_converted
from unioned u
group by 1,2,3,4,5,6,7,8
order by 2 desc

