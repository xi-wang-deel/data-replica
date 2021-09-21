{{config({
    "schema": "attribution",
    "tags": ["attribution_model"]
  })
}}

with unioned AS (
    SELECT
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel,
        clicks,
        impressions,
        conversions,
        amount_usd
    FROM {{ref('stg_linkedin_campaign_day_aggr')}}
    UNION ALL
    SELECT
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel,
        clicks,
        impressions,
        conversions,
        amount_usd
    FROM {{ref('stg_facebook_campaign_day_aggr')}}
    UNION ALL
    SELECT
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel,
        clicks,
        impressions,
        conversions,
        amount_usd
    FROM {{ref('stg_google_campaign_day_aggr')}}
    UNION ALL
    SELECT
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel,
        clicks,
        impressions,
        conversions,
        amount_usd
    FROM {{ref('stg_bing_campaign_day_aggr')}}
    UNION ALL
    SELECT
        day,
        campaign_id::string as campaign_id,
        campaign_name,
        channel,
        clicks,
        impressions,
        conversions,
        amount_usd
    FROM {{ref('stg_twitter_campaign_day_aggr')}}
)

SELECT
    DAY,
    CAMPAIGN_ID,
    CAMPAIGN_NAME,
    CHANNEL,
    CLICKS,
    IMPRESSIONS,
    CONVERSIONS,
    AMOUNT_USD
FROM unioned

