{{ config({
    "schema": "attribution",
    "tags": ["linkedin", "att_model"]
  })
}}

with campaign_history_raw as (
select
    id as campaign_id,
    name as campaign_name,
    row_number() over (partition by id order by last_modified_time desc) as newest
from {{ source('linkedin_ads', 'campaign_history') }}
),

campaign_history as (
select
    *
from campaign_history_raw
where newest = 1
)

select
    date_trunc('day',abc.day) as day,
    abc.campaign_id as campaign_id,
    ch.campaign_name,
    'linkedin_paid_ads' as channel,
    sum(coalesce(abc.clicks,0)) as clicks,
    sum(coalesce(abc.impressions,0)) as impressions,
    sum(coalesce(abc.total_engagements,0)) as engagements,
    sum(coalesce(abc.external_website_post_click_conversions,0)) as conversions,
    sum(coalesce(abc.cost_in_usd,0)) as amount_usd
from {{ source('linkedin_ads', 'ad_analytics_by_campaign') }} abc
left join campaign_history ch
    on abc.campaign_id = ch.campaign_id
group by 1,2,3,4
order by 1 desc