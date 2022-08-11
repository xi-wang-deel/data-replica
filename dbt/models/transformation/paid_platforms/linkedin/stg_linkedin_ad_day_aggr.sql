{{ config({
    "schema": "attribution",
    "tags": ["linkedin", "att_model"]
  })
}}


with ad_id_name_base as (
select
    split_part(split_part(landing_page_query, 'hsa_ad=', 2), '&', 1) as ad_id,
    split_part(split_part(landing_page_query, 'utm_content=', 2), '&', 1) as ad_name,
    max(time) as last_usage_time
from --heap_raw.heap.sessions
    {{ source('heap','sessions') }}
where utm_source = 'linkedin'
    and landing_page_query ilike '%hsa_ad%'
group by 1,2
),

ad_id_name as (
select
    ad_id,
    last_value(ad_name) over (partition by ad_id order by last_usage_time) as ad_name
from ad_id_name_base
where ad_id is not null
    and ad_id != ''
),

creative_campaign as (
select
    id as ad_id,
    last_value(campaign_id) over (partition by id order by last_modified_time) as last_campaign_id
from --raw.linkedin_ads.creative_history
    {{ source('linkedin_ads','creative_history') }}

),

campaign_id_name as (
select
    campaign_id,
    last_value(campaign_name) over (partition by campaign_id order by day) as last_campaign_name
from --transformation.dbt_attribution.stg_linkedin_campaign_day_aggr
    {{ ref('stg_linkedin_campaign_day_aggr') }}
)

select
    date_trunc('day', abc.day)::date as day,
    ain.ad_name,
    cin.last_campaign_name as campaign_name,
    'linkedin_paid_ads' as channel,
    sum(coalesce(abc.impressions, 0)) as impressions,
    sum(coalesce(abc.clicks, 0)) as clicks,
    sum(coalesce(abc.total_engagements, 0)) as engagements,
    sum(coalesce(abc.external_website_post_click_conversions, 0)) as conversions,
    sum(coalesce(abc.cost_in_usd, 0)) as amount_usd
from --raw.linkedin_ads.ad_analytics_by_creative abc
    {{ source('linkedin_ads', 'ad_analytics_by_creative') }} abc
left join ad_id_name ain
    on abc.creative_id = ain.ad_id
left join creative_campaign cc
    on abc.creative_id = cc.ad_id
left join campaign_id_name cin
    on cin.campaign_id = cc.last_campaign_id
where ain.ad_name is not null
group by 1,2,3