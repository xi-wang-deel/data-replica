{{ config({
    "schema": "attribution",
    "tags": ["facebook", "att_model"]
  })
}}

with campaign_history as (
    select
        adset_id as campaign_id,
        adset_name as campaign_name
    from--raw.facebook_ads.adset_insights
        {{ source('facebook_ads', 'adset_insights') }}
    qualify row_number() over (partition by adset_name order by date desc) = 1
),

adset_insights_actions as (
select
    adset_id,
    date,
    sum(case when aia.action_type = 'post_engagement' then aia.value end) as engagements,
    sum(case when aia.action_type = 'offsite_conversion.custom.257027565834385' then aia.value end) as conversions
from --raw.facebook_ads.adset_insights_actions aia
     {{ source('facebook_ads', 'adset_insights_actions') }} aia
where aia.action_type in ('offsite_conversion.custom.257027565834385', 'post_engagement')
group by 1,2
)

select
    date_trunc('day',ai.date) as day,
    c.campaign_id,
    ai.adset_name as campaign_name,
    'facebook' as channel_group,
    'facebook_paid_ads' as channel,
    sum(coalesce(ai.inline_link_clicks,0)) as clicks,
    sum(coalesce(ai.impressions,0)) as impressions,
    sum(coalesce(aia.engagements, 0)) as engagements,
    sum(coalesce(aia.conversions, 0)) as conversions,
    sum(coalesce(ai.spend,0)) as amount_usd
from --raw.facebook_ads.adset_insights ai
     {{ source('facebook_ads', 'adset_insights') }} ai
left join adset_insights_actions aia
    on ai.adset_id = aia.adset_id
    and ai.date = aia.date
left join campaign_history c
    on ai.adset_name = c.campaign_name
group by 1,2,3
order by 1 desc