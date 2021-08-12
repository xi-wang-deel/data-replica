{{config({
    "schema": "attribution",
    "tags": ["attribution_model"]
  })
}}

SELECT
        DATE_TRUNC('day',ai.date) AS day,
        ai.ADSET_ID as campaign_id,
        ai.ADSET_NAME AS campaign_name,
        'facebook_paid_ads' as channel,
        SUM(COALESCE(inline_link_clicks,0)) AS clicks,
        SUM(COALESCE(impressions,0)) AS impressions,
        SUM(COALESCE(value,0)) as conversions,
        SUM(COALESCE(spend,0)) as amount_usd
FROM RAW.FACEBOOK_ADS.ADSET_INSIGHTS ai
LEFT JOIN RAW.FACEBOOK_ADS.ADSET_INSIGHTS_ACTIONS aia
    ON AI.ADSET_ID = AIA.ADSET_ID
    AND AI.DATE = AIA.DATE
    AND AIA.ACTION_TYPE = 'offsite_conversion.custom.257027565834385'
GROUP BY 1,2,3,4
ORDER BY 1 DESC