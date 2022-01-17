{{config({
    "schema": "attribution",
    "tags": ["twitter", "att_model"]
  })
}}

WITH campaign_history AS(
    SELECT *
    FROM(
        SELECT
            id AS campaign_id,
            name AS campaign_name,
            row_number() OVER (PARTITION BY ID ORDER BY updated_at DESC) newest
        FROM {{source('twitter_ads','line_item_history')}}) temp
    WHERE newest = 1
)

SELECT
    DATE_TRUNC('day',abc.date) as day,
    abc.line_item_ID AS campaign_id,
    ch.campaign_name,
    'twitter_paid_ads' as channel,
    SUM(COALESCE(clicks,0)) AS clicks,
    SUM(COALESCE(impressions,0)) AS impressions,
    SUM(COALESCE(conversion_custom_metric,0)) AS conversions,
    SUM(COALESCE(abc.billed_charge_local_micro/1000000,0)) as amount_usd
FROM {{source('twitter_ads','line_item_report')}} abc
LEFT JOIN campaign_history ch
    ON abc.line_item_ID = ch.campaign_id
GROUP BY 1,2,3,4
ORDER BY 1 DESC