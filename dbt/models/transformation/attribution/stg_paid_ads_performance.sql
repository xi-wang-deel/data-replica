{{ config({
    "schema": "dbt_attribution",
    "tags": ["attribution_model"]
}) }}

with all_platform_data as (
select *
from --transformation.dbt_attribution.stg_paid_ad_day_aggr
    {{ ref('stg_paid_ad_day_aggr') }}
where day >= '2021-06-01'
),

lead_attribution_data as (
select
    date_trunc(day, created_date)::date as day,
    channel_group,
    channel,
    ad,
    campaign,
    coalesce(sum(object_created), 0) as object_created,
    coalesce(sum(demo_booked), 0) as demo_booked,
    coalesce(sum(demo_completed), 0) as demo_completed,
    coalesce(sum(converted_to_opp), 0) as converted_to_opp,
    coalesce(sum(opp_closed_won), 0) as opp_closed_won
from --analytics.dbt_marketing.fact_inbound_leads_attribution
    {{ ref('fact_inbound_leads_attribution') }}
where created_date >= '2021-06-01'
    and channel in ('facebook_paid_ads', 'linkedin_paid_ads') --as of july22, ad level metrics are only available for fb and li
group by 1,2,3,4,5
),

unioned as (
    select distinct
        day,
        channel_group,
        channel,
        ad_name as ad,
        campaign_name as campaign
    from all_platform_data
    union
    select distinct
        day,
        channel_group,
        channel,
        ad,
        campaign
    from lead_attribution_data
)

select
    coalesce(p.day, l.day) as day,
    coalesce(p.ad_name, l.ad) as ad_name,
    coalesce(p.campaign_name, l.campaign) as campaign,
    cp.campaign_region,
    cp.campaign_type,
    cp.campaign_group,
    concat(cp.campaign_region, '-', cp.campaign_tier) as tier,
    cp.ad_type,
    coalesce(p.channel_group, l.channel_group) as channel_group,
    coalesce(p.channel, l.channel) as channel,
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
from unioned u
left join all_platform_data p
    on p.channel = u.channel
    and p.campaign_name = u.campaign
    and p.ad_name = u.ad
    and p.day = u.day
left join lead_attribution_data l
    on u.channel = l.channel
    and u.campaign = l.campaign
    and u.ad = l.ad
    and u.day = l.day
left join --analytics.dbt_marketing.dim_campaign cp
    {{ ref('dim_campaign') }} cp
    on cp.campaign_name = u.campaign
    and cp.channel_group = u.channel_group
    and cp.channel = u.channel
group by 1,2,3,4,5,6,7,8,9,10