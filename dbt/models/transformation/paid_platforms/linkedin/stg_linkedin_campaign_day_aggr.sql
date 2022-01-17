{{config({
    "schema": "attribution",
    "tags": ["linkedin", "att_model"]
  })
}}

WITH campaign_history AS(
    SELECT *
    FROM(
        SELECT
            ID AS campaign_id,
            name AS campaign_name,
            row_number() OVER (PARTITION BY ID ORDER BY LAST_MODIFIED_TIME DESC) newest
        FROM {{source('linkedin_ads','campaign_history')}}) temp
    WHERE newest = 1
)

SELECT
    DATE_TRUNC('day',abc.DAY) as day,
    abc.CAMPAIGN_ID AS campaign_id,
    ch.campaign_name,
    'linkedin_paid_ads' as channel,
    SUM(COALESCE(clicks,0)) AS clicks,
    SUM(COALESCE(impressions,0)) AS impressions,
    SUM(COALESCE(external_website_post_click_conversions,0)) AS conversions,
    SUM(COALESCE(cost_in_usd,0)) as amount_usd
FROM {{source('linkedin_ads','ad_analytics_by_campaign')}} abc
LEFT JOIN campaign_history ch
    ON abc.CAMPAIGN_ID = ch.campaign_id
GROUP BY 1,2,3,4
ORDER BY 1 DESC