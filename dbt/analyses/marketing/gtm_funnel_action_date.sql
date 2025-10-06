{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"],
    enabled = False
) }}

with leads_data as (
    select *
    --from DEV_ANALYTICS.DBT_MARKETING.FACT_INBOUND_LEADS_ATTRIBUTION
    from {{ ref('fact_inbound_leads_attribution') }}
),

unioned as (
    select
        date_trunc('day', created_date) as date,
        country_code,
        campaign_region,
        tier,
        company_size,
        channel_group,
        channel,
        campaign,
        ad,
        owner_id,
        'object_created' as category,
        sum(object_created) as occurences
    from leads_data
    where object_created > 0
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
    union all
    select
        date_trunc('day', created_date) as date,
        country_code,
        campaign_region,
        tier,
        company_size,
        channel_group,
        channel,
        campaign,
        ad,
        owner_id,
        'demo_booked' as category,
        sum(demo_booked) as occurences
    from leads_data
    where demo_booked > 0
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
    union all
    select
        date_trunc('day', coalesce(first_demo_date, created_date)) as date,
        country_code,
        campaign_region,
        tier,
        company_size,
        channel_group,
        channel,
        campaign,
        ad,
        owner_id,
        'demo_completed' as category,
        sum(demo_completed) as occurences
    from leads_data
    where demo_completed > 0
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
    union all
    select
        date_trunc('day', coalesce(sales_qualified_date, opp_created_date, converted_date, created_date)) as date,
        country_code,
        campaign_region,
        tier,
        company_size,
        channel_group,
        channel,
        campaign,
        ad,
        owner_id,
        'converted_to_opp' as category,
        sum(converted_to_opp) as occurences
    from leads_data
    where converted_to_opp > 0
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
),

pivoted as (
    select
        u.date,
        u.country_code,
        u.campaign_region,
        u.tier,
        u.company_size,
        u.channel_group,
        u.channel,
        u.campaign,
        u.ad,
        u.owner_id,
        coalesce(sum(case when u.category = 'object_created' then u.occurences end), 0) as object_created,
        coalesce(sum(case when u.category = 'demo_booked' then u.occurences end), 0) as demo_booked,
        coalesce(sum(case when u.category = 'demo_completed' then u.occurences end), 0) as demo_completed,
        coalesce(sum(case when u.category = 'converted_to_opp' then u.occurences end), 0) as converted_to_opp
    from unioned as u
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
)

select
    u.{{ dbt_utils.generate_surrogate_key(['u.date', 'u.country_code', 'u.company_size', 'u.channel', 'u.campaign', 'u.ad', 'u.owner_id']) }} as pk,
    u.date,
    u.country_code,
    u.campaign_region,
    u.tier,
    u.company_size,
    u.channel_group,
    u.channel,
    u.campaign,
    u.ad,
    u.owner_id,
    sum(object_created) as object_created,
    sum(demo_booked) as demo_booked,
    sum(demo_completed) as demo_completed,
    sum(converted_to_opp) as converted_to_opp
from pivoted as u
group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
