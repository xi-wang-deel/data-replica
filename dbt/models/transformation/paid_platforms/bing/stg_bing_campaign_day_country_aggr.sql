{{config({
    "schema": "attribution",
    "tags": ["attribution_model"]
  })
}}

WITH campaign_history AS(
    SELECT *
    FROM(
        SELECT
            id AS campaign_id,
            name AS campaign_name,
            row_number() OVER (PARTITION BY ID ORDER BY MODIFIED_TIME DESC) newest
        FROM {{source('bing_ads','campaign_history')}}) temp
    WHERE newest = 1
)

SELECT
    DATE_TRUNC('day',abc.date) as day,
    abc.country,
    abc.CAMPAIGN_ID AS campaign_id,
    ch.campaign_name,
    'bing_paid_ads' as channel,
    SUM(COALESCE(clicks,0)) AS clicks,
    SUM(COALESCE(impressions,0)) AS impressions,
    --SUM(COALESCE(conversions,0)) AS conversions,
    SUM(COALESCE(spend,0)) as amount_usd
FROM {{source('bing_ads','user_location_performance_daily_report')}} abc
LEFT JOIN campaign_history ch
    ON abc.CAMPAIGN_ID = ch.campaign_id
GROUP BY 1,2,3,4,5
ORDER BY 1 DESC