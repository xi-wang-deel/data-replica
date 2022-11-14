{{ config({
    "schema": "attribution",
    "tags": ["facebook", "att_model"]
  })
}}

with ad_insights_actions as (
select
    ad_id,
    date,
    sum(case when aia.action_type = 'post_engagement' then aia.value end) as engagements,
    sum(case when aia.action_type = 'offsite_conversion.custom.257027565834385' then aia.value end) as conversions
from --raw.facebook_ads.all_levels_insights_actions aia
     {{ source('facebook_ads', 'all_levels_insights_actions') }} aia
where aia.action_type in ('offsite_conversion.custom.257027565834385', 'post_engagement')
group by 1,2
)

select
    ai.date as day,
    ai.ad_name,
    ai.adset_name as campaign_name,
    --ai.campaign_name,
    'facebook' as channel_group,
    'facebook_paid_ads' as channel,
    coalesce(sum(ai.impressions), 0) as impressions,
    coalesce(sum(ai.inline_link_clicks), 0) as clicks,
    coalesce(sum(aia.engagements), 0) as engagements,
    coalesce(sum(aia.conversions), 0) as conversions,
    coalesce(sum(ai.spend), 0) as amount_usd
from --raw.facebook_ads.all_levels_insights ai
    {{ source('facebook_ads', 'all_levels_insights') }} ai
left join ad_insights_actions aia
    on ai.ad_id = aia.ad_id
    and ai.date = aia.date
group by 1,2,3