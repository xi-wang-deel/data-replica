{{ config({
    "schema": "dbt_attribution",
    "tags": ["attribution_model"]
  })
}}

with unioned as (
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        engagements,
        conversions,
        amount_usd
    from {{ ref('stg_linkedin_campaign_day_aggr') }}
    union
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        engagements,
        conversions,
        amount_usd
    from {{ ref('stg_facebook_campaign_day_aggr') }}
    union
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        null as engagements,
        conversions,
        amount_usd
    from {{ ref('stg_google_campaign_day_aggr') }}
    union
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        null as engagements,
        conversions,
        amount_usd
    from {{ ref('stg_bing_campaign_day_aggr') }}
    union
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        engagements,
        conversions,
        amount_usd
    from {{ ref('stg_twitter_campaign_day_aggr') }}
    where not(clicks = 0
        and impressions = 0
        and conversions = 0
        and amount_usd = 0)
    union
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        engagements,
        conversions,
        amount_usd
    from {{ ref('stg_bench_campaign_day_aggr') }}
    union
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        engagements,
        conversions,
        amount_usd
    from {{ ref('stg_blind_campaign_day_aggr') }}
    union
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        sum(clicks) as clicks,
        sum(impressions) as impressions,
        sum(engagements) as engagements,
        sum(conversions) as conversions,
        sum(amount_usd) as amount_usd
    from {{ ref('stg_quora_ad_day_aggr') }}
    {{ dbt_utils.group_by(n=5) }}
    union
    select
        day,
        null as campaign_id,
        campaign_name as campaign_name,
        channel_group,
        channel,
        sum(clicks) as clicks,
        sum(impressions) as impressions,
        sum(engagements) as engagements,
        sum(conversions) as conversions,
        sum(amount_usd) as amount_usd
    from {{ ref('stg_capterra_campaign_day_aggr') }}
    {{ dbt_utils.group_by(n=5) }}
        union
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        sum(clicks) as clicks,
        sum(impressions) as impressions,
        sum(engagements) as engagements,
        sum(conversions) as conversions,
        sum(amount_usd) as amount_usd
    from {{ ref('stg_tiktok_ad_day_aggr') }}
    {{ dbt_utils.group_by(n=5) }}
    union
        select
        day,
        null as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        engagements,
        conversions,
        amount_usd
    from {{ ref('stg_peoplemanagingpeople_campaign_day_aggr') }}
)

select
    u.day,
    u.campaign_id,
    u.campaign_name,
    u.channel_group,
    u.channel,
    u.clicks,
    u.impressions,
    u.engagements,
    u.conversions,
    u.amount_usd
from
    unioned u
