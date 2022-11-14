{{ config({
    "schema": "attribution",
    "tags": ["bing", "att_model"]
  }) }}

with campaign_history as (
    select
        id as campaign_id,
        name as campaign_name
    from {{ source('bing_ads','campaign_history') }}
    qualify row_number() over (partition by id order by modified_time desc) = 1
)

select
    date_trunc('day',abc.date) as day,
    abc.country,
    abc.campaign_id::varchar(256) as campaign_id,
    ch.campaign_name,
    'bing' as channel_group,
    'bing_paid_ads' as channel,
    sum(coalesce(abc.clicks,0)) as clicks,
    sum(coalesce(abc.impressions,0)) as impressions,
    --sum(coalesce(conversions,0)) as conversions,
    sum(coalesce(abc.spend,0)) as amount_usd
from {{ source('bing_ads','user_location_performance_daily_report') }} abc
left join campaign_history ch
    on abc.campaign_id = ch.campaign_id
group by 1,2,3,4
order by 1 desc