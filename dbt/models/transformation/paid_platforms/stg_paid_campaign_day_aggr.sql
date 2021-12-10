{{config({
    "schema": "attribution",
    "tags": ["attribution_model"]
  })
}}

with unioned as (
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel,
        clicks,
        impressions,
        conversions,
        amount_usd
    from {{ ref('stg_linkedin_campaign_day_aggr') }}
    union all
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel,
        clicks,
        impressions,
        conversions,
        amount_usd
    from {{ ref('stg_facebook_campaign_day_aggr') }}
    union all
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel,
        clicks,
        impressions,
        conversions,
        amount_usd
    from {{ ref('stg_google_campaign_day_aggr') }}
    union all
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel,
        clicks,
        impressions,
        conversions,
        amount_usd
    from {{ ref('stg_bing_campaign_day_aggr') }}
    union all
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel,
        clicks,
        impressions,
        conversions,
        amount_usd
    from {{ ref('stg_twitter_campaign_day_aggr') }}
    union all
    select
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel,
        clicks,
        impressions,
        conversions,
        amount_usd
    from {{ ref('stg_funnel_io_campaign_day_aggr') }}
)

select
    day,
    campaign_id,
    campaign_name,
    channel,
    clicks,
    impressions,
    conversions,
    amount_usd
from unioned
where not(clicks = 0
    and impressions = 0
    and conversions = 0
    and amount_usd = 0)

