{{ config({
    "schema": "dbt_attribution",
    "tags": ["google"]
  })
}}


select
    date as day,
    ad_name,
    ad_id,
    ad_set_name as campaign_name,
    ad_set_id as campaign_id,
    'other_paid_social' as channel_group,
    'quora_paid_ads' as channel,
    sum(clicks) as clicks,
    sum(impressions) as impressions,
    null as engagements,
    sum(conversions) as conversions,
    sum(cost) as amount_usd
from
    {{ source('funnel__nig9bo63rtl_nmjzfyy', 'quora') }}
    {{ dbt_utils.group_by(n=7) }}