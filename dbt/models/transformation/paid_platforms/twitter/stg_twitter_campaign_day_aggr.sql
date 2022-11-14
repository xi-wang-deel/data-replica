{{ config({
    "schema": "attribution",
    "tags": ["twitter", "att_model"]
  })
}}

with campaign_name_id_match as (
select
    id as campaign_id,
    name as campaign_name
from --raw.twitter_ads.line_item_history
    {{ source('twitter_ads','line_item_history') }}
qualify row_number() over (partition by id order by updated_at desc) = 1
),

base as (
select
    date_trunc('day',abc.date) as day,
    'twitter' as channel_group,
    'twitter_paid_ads' as channel,
    cni.campaign_name,
    abc.line_item_id as campaign_id,
    sum(coalesce(abc.clicks,0)) as clicks,
    sum(coalesce(abc.impressions,0)) as impressions,
    sum(coalesce(abc.engagements,0)) as engagements,
    sum(coalesce(abc.conversion_custom_metric,0)) as conversions,
    sum(coalesce(abc.billed_charge_local_micro / 1000000,0)) as amount_usd
from --raw.twitter_ads.line_item_report abc
    {{ source('twitter_ads', 'line_item_report') }} abc
left join campaign_name_id_match cni
    on abc.line_item_id = cni.campaign_id
group by 1,2,3,4,5
),

campaign_history as (
select
    id as campaign_id,
    name as campaign_name
from --raw.twitter_ads.line_item_history
    {{ source('twitter_ads','line_item_history') }}
qualify row_number() over (partition by name order by updated_at desc) = 1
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