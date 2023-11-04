{{ config({
    "schema": "dbt_attribution",
    "tags": ["google"]
  })
}}

select
    date as day,
    location as country,
    null as campaign_name,
    null as campaign_id,
    'review-sites' as channel_group,
    'capterra' as channel,
    sum(clicks) as clicks,
    sum(impressions) as impressions,
    null as engagements,
    sum(conversions) as conversions,
    sum(spend) as amount_usd
from
    {{ source('funnel__nig9bo63rtl_nmjzfyy', 'capterra') }}
    {{ dbt_utils.group_by(n=6) }}