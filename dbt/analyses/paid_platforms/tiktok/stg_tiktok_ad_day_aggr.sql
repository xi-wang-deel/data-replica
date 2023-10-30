{{ config({
    "schema": "dbt_attribution",
    "tags": ["google"]
  })
}}

select
    stat_time_day as day,
    ad_name,
    ad_id,
    adgroup_name as campaign_name,
    adgroup_id as campaign_id,
    'other_paid_social' as channel_group,
    'tiktok' as channel,
    sum(clicks) as clicks,
    sum(impressions) as impressions,
    sum(anchor_clicks + duet_clicks + likes + clicks_on_music_disc + paid_comments + paid_follows
        + paid_shares + stitch_clicks) as engagements,
    sum(conversions) as conversions,
    sum(stat_cost) as amount_usd
from
    {{ source('funnel__nig9bo63rtl_nmjzfyy', 'tiktok') }}
{{ dbt_utils.group_by(n=7) }}
