{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with final_heap_model as (
    (select
        period,
        country,
        channel,
        campaign,
        company_size,
        sum(case when category = 'attribution_uniques' then occurences end) as attribution_uniques,
        sum(case when category = 'attribution_demo_form_submitted' then occurences end) as attribution_demo_form_submitted,
        sum(case when category = 'attribution_demo_booked' then occurences end) as attribution_demo_booked,
        sum(case when category = 'attribution_demo_completed' then occurences end) as attribution_demo_completed,
        sum(case when category = 'attribution_demo_converted' then occurences end) as attribution_demo_converted,
        sum(case when category = 'attribution_demo_closed' then occurences end) as attribution_demo_closed,
        sum(case when category = 'attribution_revenue' then occurences end) as attribution_revenue
    from --transformation.dbt_attribution.attribution_whole_funnel_countries
        {{ ref('attribution_whole_funnel_countries') }}
    where
        period >= '2021-06-01'
        and channel in ('linkedin_paid_ads', 'google_paid_ads', 'facebook_paid_ads', 'bing_paid_ads', 'twitter_paid_ads', 'quora_paid_ads', 'capterra',
                        'reddit_paid_ads', 'natural_intelligence', 'peoplemanagingpeople', 'other_paid_ads', 'shortlister', 'tlnt', 'personnel-today',
                        'owler', 'fast-company-compass', 'financial-blind-spot', 'top-business-tech', 'startup-curated')
    group by 1,2,3,4,5)
    union
    (select distinct
        day as period,
        country,
        channel,
        campaign_name as campaign,
        null as company_size,
        0 as attribution_uniques,
        0 as attribution_demo_form_submitted,
        0 as attribution_demo_booked,
        0 as attribution_demo_completed,
        0 as attribution_demo_converted,
        0 as attribution_demo_closed,
        0 as attribution_revenue
    from --transformation.dbt_attribution.stg_linkedin_campaign_day_country_aggr l
        {{ ref('stg_linkedin_campaign_day_country_aggr') }}
    ) --added to have linkedin country for join later
    union
    (select distinct
        day as period,
        country,
        channel,
        campaign_name as campaign,
        null as company_size,
        0 as attribution_uniques,
        0 as attribution_demo_form_submitted,
        0 as attribution_demo_booked,
        0 as attribution_demo_completed,
        0 as attribution_demo_converted,
        0 as attribution_demo_closed,
        0 as attribution_revenue
    from --transformation.dbt_attribution.stg_twitter_campaign_day_country_aggr t
        {{ ref('stg_twitter_campaign_day_country_aggr') }}
    ) --added to have twitter country for join later
),

all_platform_data_google as (
    select
        *,
        'not-available' as company_size
    from --transformation.dbt_attribution.stg_paid_campaign_day_country_aggr
        {{ ref('stg_paid_campaign_day_country_aggr') }}
    where day >= '2021-06-01'
        and channel in ('google_paid_ads')
),

all_platform_data_other as (
    select
        *,
        'not-available' as company_size
    from --transformation.dbt_attribution.stg_paid_campaign_day_country_aggr
        {{ ref('stg_paid_campaign_day_country_aggr') }}
    where day >= '2021-06-01'
        and channel in ('linkedin_paid_ads', 'facebook_paid_ads', 'bing_paid_ads', 'twitter_paid_ads', 'quora_paid_ads', 'capterra', 'reddit_paid_ads',
                        'natural_intelligence', 'peoplemanagingpeople', 'other_paid_ads', 'shortlister', 'tlnt', 'personnel-today', 'owler',
                        'fast-company-compass', 'financial-blind-spot', 'top-business-tech', 'startup-curated')
),

final_table_base as (
select
    coalesce(a.day, b.day, fhm.period)::date as day,
    coalesce(a.country, b.country, fhm.country) as country,
    coalesce(fhm.company_size, a.company_size, b.company_size) as company_size,
    coalesce(a.channel, b.channel, fhm.channel) as channel,
    coalesce(a.campaign_name, b.campaign_name, fhm.campaign,'campaign_not_available') as campaign,
    coalesce(a.clicks, b.clicks, 0) as clicks,
    coalesce(a.impressions, b.impressions, 0) as impressions,
    coalesce(a.amount_usd, b.amount_usd, 0) as spend,
    coalesce(fhm.attribution_uniques, 0) as uniques,
    coalesce(fhm.attribution_demo_form_submitted, 0) as demo_form_submitted,
    coalesce(fhm.attribution_demo_booked, 0) as demo_booked,
    coalesce(fhm.attribution_demo_completed, 0) as demo_completed,
    coalesce(fhm.attribution_demo_converted, 0) as demo_converted,
    coalesce(fhm.attribution_demo_closed, 0) as demo_closed,
    coalesce(fhm.attribution_revenue, 0) as revenue
from
    final_heap_model as fhm
    full outer join all_platform_data_other as a
        on a.day::date = fhm.period::date
        and a.campaign_name = fhm.campaign
        and a.country = fhm.country
        and a.company_size = fhm.company_size
    full outer join all_platform_data_google as b
        on b.day::date = fhm.period::date
        and b.campaign_id::text = fhm.campaign::text
        and b.country = fhm.country
        and b.company_size = fhm.company_size
),

google_id_overwrite as (
    select distinct
        campaign_id,
        last_value(campaign_name) over (partition by campaign_id order by campaign_id) as campaign_name
    from all_platform_data_google
    where campaign_id in (select distinct campaign
                        from final_table_base
                        where channel = 'google_paid_ads'
                            and campaign rlike '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
),

final_table as (
select
    f.day,
    f.country,
    f.company_size,
    f.channel,
    coalesce(o.campaign_name, f.campaign) as campaign,
    f.clicks,
    f.impressions,
    f.spend,
    f.uniques,
    f.demo_form_submitted,
    f.demo_booked,
    f.demo_completed,
    f.demo_converted,
    f.demo_closed,
    f.revenue
from final_table_base f
left join google_id_overwrite o
    on f.campaign = o.campaign_id::text
)

select
    {{ dbt_utils.surrogate_key(['f.day', 'f.country', 'f.company_size', 'f.channel', 'f.campaign', 'campaign_type', 'campaign_region']) }} as pk,
    f.day,
    f.country,
    f.company_size,
    f.channel,
    f.campaign,
    coalesce(dc.campaign_type, 'not-matched') as campaign_type,
    coalesce(dc.campaign_group, 'not-matched') as campaign_group,
    coalesce(dc.ad_type, 'not-matched') as ad_type,
    ifnull(iff(dc.campaign_region is null, c.deel_region, dc.campaign_region), 'not-matched') as campaign_region,
    iff(dc.campaign_tier is not null, concat(dc.campaign_region, '-', dc.campaign_tier), rt.region_tier) as tier,
    f.clicks,
    f.impressions,
    f.spend,
    case when dc.campaign_group = 'acquisition' then coalesce(f.spend, 0) end as spend_acq,
    f.uniques,
    f.demo_form_submitted,
    f.demo_booked,
    f.demo_completed,
    f.demo_converted,
    f.demo_closed,
    f.revenue
from final_table f
left join --analytics.dbt_marketing.dim_campaign dc
        {{ ref('dim_campaign') }} as dc
    on dc.campaign_name = f.campaign
    and dc.channel = f.channel
left join --analytics.dbt.dim_country as c
    {{ ref('dim_country') }} as c
    on c.name = f.country
left join --raw.google_sheets.dim_region_tiers rt
    {{ source('google_sheets','dim_region_tiers') }} as rt
    on c.name = rt.country_name
    and c.deel_region = rt.deel_region
