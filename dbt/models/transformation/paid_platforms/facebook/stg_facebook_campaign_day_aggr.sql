{{ config({
    "schema": "attribution",
    "tags": ["facebook", "att_model"]
  })
}}

select
        date_trunc('day',ai.date) as day,
        ai.adset_id as campaign_id,
        ai.adset_name as campaign_name,
        'facebook_paid_ads' as channel,
        sum(coalesce(ai.inline_link_clicks,0)) as clicks,
        sum(coalesce(ai.impressions,0)) as impressions,
        coalesce(sum(case when aia.action_type = 'post_engagement' then aia.value end), 0) as engagements,
        coalesce(sum(case when aia.action_type = 'offsite_conversion.custom.257027565834385' then aia.value end), 0) as conversions,
        sum(coalesce(ai.spend,0)) as amount_usd
from {{ source('facebook_ads', 'adset_insights') }} ai
left join {{ source('facebook_ads', 'adset_insights_actions') }} aia
    on ai.adset_id = aia.adset_id
    and ai.date = aia.date
    and aia.action_type in ('offsite_conversion.custom.257027565834385', 'post_engagement')
group by 1,2,3,4
order by 1 desc