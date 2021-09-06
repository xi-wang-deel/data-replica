{{config({
    "schema": "attribution",
    "tags": ["attribution_model"]
  })
}}

with unioned AS (
    SELECT * FROM {{ref('stg_linkedin_campaign_day_aggr')}}
    UNION ALL
    SELECT * FROM {{ref('stg_facebook_campaign_day_aggr')}}
    UNION ALL
    SELECT * FROM {{ref('stg_google_campaign_day_aggr')}}
    UNION ALL
    SELECT * FROM {{ref('stg_bing_campaign_day_aggr')}}
)

SELECT
    DAY,
    CAMPAIGN_ID::int as CAMPAIGN_ID,
    CAMPAIGN_NAME,
    CHANNEL,
    CLICKS,
    IMPRESSIONS,
    CONVERSIONS,
    AMOUNT_USD
FROM unioned

