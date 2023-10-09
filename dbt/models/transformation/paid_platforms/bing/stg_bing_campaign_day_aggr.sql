{{ config({
    "schema": "dbt_attribution",
    "tags": ["bing"]
  }) }}

with campaign_history as (
    select
        id as campaign_id,
        name as campaign_name
    from {{ source('bing_ads', 'campaign_history') }}
    qualify row_number() over (partition by id order by modified_time desc) = 1
)

select
    date_trunc('day',abc.traffic_date) as day,
    abc.campaign_id as campaign_id,
    ch.campaign_name,
    'bing' as channel_group,
    'bing_paid_ads' as channel,
    sum(coalesce(abc.num_clicks,0)) as clicks,
    sum(coalesce(abc.num_impressions,0)) as impressions,
    sum(0) as conversions,
    sum(coalesce(abc.cost,0)) as amount_usd
from {{ ref('base_paid_platforms__bing') }} abc
left join campaign_history ch
    on abc.campaign_id = ch.campaign_id
group by 1,2,3
order by 1 desc
