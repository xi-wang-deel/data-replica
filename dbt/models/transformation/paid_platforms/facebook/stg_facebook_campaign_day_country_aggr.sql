{{config({
    "schema": "attribution",
    "tags": ["facebook", "att_model"]
  })
}}

SELECT
        DATE_TRUNC('day',aci.date) AS day,
        dc.name as country,
        aci.ADSET_ID as campaign_id,
        aci.ADSET_NAME AS campaign_name,
        'facebook_paid_ads' as channel,
        SUM(COALESCE(inline_link_clicks,0)) AS clicks,
        SUM(COALESCE(impressions,0)) AS impressions,
        SUM(COALESCE(spend,0)) as amount_usd
FROM {{source('facebook_ads','adset_country_insights')}} aci
    LEFT JOIN {{ref('dim_country')}} dc
        on aci.country = dc.alpha_2
--FROM RAW.FACEBOOK_ADS.ADSET_COUNTRY_INSIGHTS aci
GROUP BY 1,2,3,4,5
ORDER BY 1 DESC