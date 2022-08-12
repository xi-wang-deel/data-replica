{{ config({
    "schema": "attribution",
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
    date_trunc(day, lead_created_date)::date as day,
    channel,
    ad,
    campaign,
    coalesce(sum(demo_form_submitted), 0) as demo_form_submitted,
    coalesce(sum(demo_booked), 0) as demo_booked,
    coalesce(sum(demo_completed), 0) as demo_completed,
    coalesce(sum(demo_converted), 0) as demo_converted,
    coalesce(sum(demo_closed), 0) as demo_closed
from --analytics.dbt_marketing.fact_inbound_leads_attribution
    {{ ref('fact_inbound_leads_attribution') }}
where lead_created_date >= '2021-06-01'
    and channel in ('facebook_paid_ads', 'linkedin_paid_ads') --as of july22, ad level metrics are only available for fb and li
group by 1,2,3,4
),

campaign_properties as (
select distinct
    campaign_name,
    campaign_region,
    campaign_type,
    campaign_group
from --analytics.dbt_marketing.dim_campaign
    {{ ref('dim_campaign') }}
)

select
    p.day,
    p.ad_name,
    p.campaign_name as campaign,
    cp.campaign_region,
    cp.campaign_type,
    cp.campaign_group,
    p.channel,
    coalesce(sum(p.impressions), 0) as impressions,
    coalesce(sum(p.clicks), 0) as clicks,
    coalesce(sum(p.engagements), 0) as engagements,
    coalesce(sum(p.conversions), 0) as conversions,
    coalesce(sum(p.amount_usd), 0) as spend,
    coalesce(sum(l.demo_form_submitted), 0) as leads,
    coalesce(sum(l.demo_booked), 0) as demos_booked,
    coalesce(sum(l.demo_completed), 0) as demos_completed,
    coalesce(sum(l.demo_converted), 0) as demos_converted,
    coalesce(sum(l.demo_closed), 0) as demos_closed
from all_platform_data p
left join lead_attribution_data l
    on p.channel = l.channel
    and p.campaign_name = l.campaign
    and p.ad_name = l.ad
    and p.day = l.day
left join campaign_properties cp
    on cp.campaign_name = p.campaign_name
group by 1,2,3,4,5,6,7