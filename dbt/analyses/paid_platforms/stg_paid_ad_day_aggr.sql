{{ config({
    "schema": "dbt_attribution",
    "tags": ["attribution_model"]
  })
}}

with unioned as (
    select
        day,
        ad_name,
        campaign_name,
        channel_group,
        channel,
        impressions,
        clicks,
        engagements,
        conversions,
        amount_usd
    from {{ ref('stg_linkedin_ad_day_aggr') }}
    union
    select
        day,
        ad_name,
        campaign_name,
        channel_group,
        channel,
        impressions,
        clicks,
        engagements,
        conversions,
        amount_usd
    from {{ ref('stg_facebook_ad_day_aggr') }}
    union
    select
        day,
        ad_name,
        campaign_name,
        channel_group,
        channel,
        impressions,
        clicks,
        engagements,
        conversions,
        amount_usd
    from {{ ref('stg_quora_ad_day_aggr') }}
    union
    select
        day,
        ad_name,
        campaign_name,
        channel_group,
        channel,
        impressions,
        clicks,
        engagements,
        conversions,
        amount_usd
    from {{ ref('stg_tiktok_ad_day_aggr') }}
)

select
    u.day,
    u.ad_name,
    u.campaign_name,
    u.channel_group,
    u.channel,
    u.impressions,
    u.clicks,
    u.engagements,
    u.conversions,
    u.amount_usd
from
    unioned u