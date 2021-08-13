{{config({
    "schema": "attribution",
    "tags": ["attribution_model"]
  })
}}

WITH linkedin AS (
    SELECT *
    --FROM TRANSFORMATION.DBT_ATTRIBUTION.STG_LINKEDIN_CAMPAIGN_DAY_AGGR
    FROM {{ref('stg_linkedin_campaign_day_aggr')}}
),

facebook AS (
    SELECT *
    --FROM TRANSFORMATION.DBT_ATTRIBUTION.STG_FACEBOOK_CAMPAIGN_DAY_AGGR
    FROM {{ref('stg_facebook_campaign_day_aggr')}}
),

google AS (
    SELECT *
    --FROM TRANSFORMATION.DBT_ATTRIBUTION.STG_GOOGLE_CAMPAIGN_DAY_AGGR
    FROM {{ref('stg_google_campaign_day_aggr')}}
),

unioned AS (
    SELECT * FROM linkedin
    UNION ALL
    SELECT * FROM facebook
    UNION ALL
    SELECT * FROM google)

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

