{{ config({
    "schema": "attribution",
    "tags": ["twitter", "att_model"]
  })
}}

with campaign_history_raw as (
select
    id as campaign_id,
    name as campaign_name,
    row_number() over (partition by id order by updated_at desc) as newest
from {{ source('twitter_ads','line_item_history') }}
),

campaign_history as (
select
    *
from campaign_history_raw
where newest = 1
)

select
    date_trunc('day',abc.date) as day,
    abc.line_item_id as campaign_id,
    ch.campaign_name,
    'twitter_paid_ads' as channel,
    sum(coalesce(abc.clicks,0)) as clicks,
    sum(coalesce(abc.impressions,0)) as impressions,
    sum(coalesce(abc.engagements,0)) as engagements,
    sum(coalesce(abc.conversion_custom_metric,0)) as conversions,
    sum(coalesce(abc.billed_charge_local_micro / 1000000,0)) as amount_usd
from {{ source('twitter_ads', 'line_item_report') }} abc
left join campaign_history ch
    on abc.line_item_id = ch.campaign_id
group by 1,2,3,4
order by 1 desc