{{config({
    "schema": "attribution",
    "tags": ["google", "att_model"]
  })
}}

WITH campaign_history AS (
    SELECT *
    FROM (
        SELECT
            ID AS campaign_id,
            NAME AS campaign_name,
            row_number() OVER (PARTITION BY ID ORDER BY UPDATED_AT DESC) newest
        FROM {{source('google_ads','campaign_history')}} ch) temp
    WHERE newest = 1
)

SELECT
    DATE_TRUNC('day',cs.DATE) as day,
    cs.CAMPAIGN_ID as campaign_id,
    COALESCE(ch.campaign_name, 'no_name_provided') AS campaign_name,
    'google_paid_ads' as channel,
    SUM(COALESCE(CLICKS,0)) AS clicks,
    SUM(COALESCE(IMPRESSIONS,0)) AS impressions,
    SUM(COALESCE(CONVERSIONS,0)) as conversions,
    SUM(COALESCE(COST,0)) as amount_usd

FROM {{source('google_ads','campaign_stats')}} cs
LEFT JOIN campaign_history ch
    ON cs.CAMPAIGN_ID = ch.campaign_id
GROUP BY 1,2,3
ORDER BY 1 DESC