{{ config({
    "schema": "attribution",
    "tags": ["linkedin", "att_model"]
  })
}}

select
    day::date as day,
    'twitter' as country,
    campaign_id::varchar(256) as campaign_id,
    campaign_name,
    'twitter' as channel_group,
    channel,
    clicks,
    impressions,
    amount_usd
from --transformation.dbt_attribution.stg_linkedin_campaign_day_aggr
     {{ ref('stg_twitter_campaign_day_aggr') }}