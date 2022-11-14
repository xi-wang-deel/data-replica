{{ config({
    "schema": "attribution",
    "tags": ["linkedin", "att_model"]
  })
}}

with campaign_name_id_match as (
select distinct
    id as campaign_id,
    name as campaign_name
from --raw.linkedin_ads.campaign_history
    {{ source('linkedin_ads', 'campaign_history') }}
qualify row_number() over (partition by id order by last_modified_time desc) = 1
),

base as (
select
    date_trunc('day',abc.day) as day,
    'linkedin' as channel_group,
    'linkedin_paid_ads' as channel,
    cni.campaign_name,
    abc.campaign_id,
    sum(coalesce(abc.clicks,0)) as clicks,
    sum(coalesce(abc.impressions,0)) as impressions,
    sum(coalesce(abc.total_engagements,0)) as engagements,
    sum(coalesce(abc.external_website_post_click_conversions,0)) as conversions,
    sum(coalesce(abc.cost_in_usd,0)) as amount_usd
from --raw.linkedin_ads.ad_analytics_by_campaign abc
    {{ source('linkedin_ads', 'ad_analytics_by_campaign') }} abc
left join campaign_name_id_match cni
    on abc.campaign_id = cni.campaign_id
group by 1,2,3,4,5
),

campaign_history as (
select
    id as campaign_id,
    name as campaign_name
from --raw.linkedin_ads.campaign_history
    {{ source('linkedin_ads', 'campaign_history') }}
qualify row_number() over (partition by name order by last_modified_time desc) = 1
)

select
    b.day,
    ch.campaign_id,
    b.campaign_name,
    b.channel_group,
    b.channel,
    sum(b.clicks) as clicks,
    sum(b.impressions) as impressions,
    sum(b.engagements) as engagements,
    sum(b.conversions) as conversions,
    sum(b.amount_usd) as amount_usd
from base b
left join campaign_history ch
    on b.campaign_name = ch.campaign_name
group by 1,2,3,4,5