{{config({
    "schema": "attribution",
    "tags": ["attribution_model"]
  })
}}

with unioned AS (
    SELECT * FROM {{ref('stg_facebook_campaign_day_country_aggr')}}
    UNION ALL
    SELECT * FROM {{ref('stg_bing_campaign_day_country_aggr')}}
)

SELECT
    DAY,
    COUNTRY,
    CAMPAIGN_ID::int as CAMPAIGN_ID,
    CAMPAIGN_NAME,
    CHANNEL,
    CLICKS,
    IMPRESSIONS,
    AMOUNT_USD
FROM unioned

