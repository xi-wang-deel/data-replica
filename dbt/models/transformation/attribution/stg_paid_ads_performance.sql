{{ config({
    "schema": "dbt_attribution",
    "tags": ["attribution_model"]
}) }}

with all_platform_data as (
select
    *,
    'n/a' as has_hr_demo
from --transformation.dbt_attribution.stg_paid_ad_day_aggr
    {{ ref('stg_paid_ad_day_aggr') }}
where day >= '2021-06-01'
),

lead_attribution_data as (
select
    date_trunc(day, created_date)::date as day,
    channel_group,
    channel,
    ad as ad_name,
    campaign as campaign_name,
    has_hr_demo::string as has_hr_demo,
    coalesce(sum(object_created), 0) as object_created,
    coalesce(sum(demo_booked), 0) as demo_booked,
    coalesce(sum(demo_completed), 0) as demo_completed,
    coalesce(sum(converted_to_opp), 0) as converted_to_opp,
    coalesce(sum(opp_closed_won), 0) as opp_closed_won
from --analytics.dbt_marketing.fact_inbound_leads_attribution
    {{ ref('fact_inbound_leads_attribution') }}
where created_date >= '2021-06-01'
    and channel in ('facebook_paid_ads', 'linkedin_paid_ads') --as of july22, ad level metrics are only available for fb and li
group by 1,2,3,4,5,6
)

select
    coalesce(l.day, p.day)::date as day,
    coalesce(l.channel_group, p.channel_group) as channel_group,
    coalesce(l.channel, p.channel) as channel,
    coalesce(l.campaign_name, p.campaign_name) as campaign,
    coalesce(l.ad_name, p.ad_name) as ad_name,
    coalesce(l.has_hr_demo, p.has_hr_demo) as has_hr_demo,
    cp.campaign_region,
    cp.campaign_type,
    cp.campaign_group,
    concat(cp.campaign_region, '-', cp.campaign_tier) as tier,
    cp.ad_type,
    coalesce(sum(p.impressions), 0) as impressions,
    coalesce(sum(p.clicks), 0) as clicks,
    coalesce(sum(p.engagements), 0) as engagements,
    coalesce(sum(p.conversions), 0) as conversions,
    coalesce(sum(p.amount_usd), 0) as spend,
    coalesce(sum(l.object_created), 0) as object_created,
    coalesce(sum(l.demo_booked), 0) as demo_booked,
    coalesce(sum(l.demo_completed), 0) as demo_completed,
    coalesce(sum(l.converted_to_opp), 0) as converted_to_opp,
    coalesce(sum(l.opp_closed_won), 0) as opp_closed_won
from lead_attribution_data l
full outer join all_platform_data p
    on l.channel_group = p.channel_group
    and l.channel = p.channel
    and l.campaign_name = p.campaign_name
    and l.ad_name = p.ad_name
    and l.day::date = p.day::date
left join --analytics.dbt_marketing.dim_campaign cp
    {{ ref('dim_campaign') }} cp
    on cp.campaign_name = coalesce(l.campaign_name, p.campaign_name)
    and cp.channel_group = coalesce(l.channel_group, p.channel_group)
    and cp.channel = coalesce(l.channel, p.channel)
group by 1,2,3,4,5,6,7,8,9,10,11