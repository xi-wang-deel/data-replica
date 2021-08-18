{{ config(
    schema = "marketing",
    database = "dev_analytics" if target.name == "dev_env" else "analytics",
    materialized = "table",
    tags = ["attribution_model"]
) }}

WITH final_heap_model AS(
    SELECT *
    --FROM TRANSFORMATION.DBT_ATTRIBUTION.ATTRIBUTION_WHOLE_FUNNEL_PIVOT
    FROM {{ref('attribution_whole_funnel_pivot')}}
    WHERE
        period >= '2021-06-01'
        AND channel IN ('linkedin_paid_ads','google_paid_ads','facebook_paid_ads')
    ORDER BY 1 DESC
),

all_platform_data AS(
    SELECT *
    --FROM TRANSFORMATION.DBT_ATTRIBUTION.STG_PAID_CAMPAIGN_DAY_AGGR
    FROM {{ref('stg_paid_campaign_day_aggr')}}
    WHERE day >= '2021-06-01'
),

final AS(
    SELECT
        COALESCE(a.day,b.day,final_heap_model.period)::date AS day,
        COALESCE(a.channel,b.channel,final_heap_model.channel) AS channel,
        COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign,'campaign_not_available') AS campaign,
        CASE
            WHEN COALESCE(a.channel,b.channel,final_heap_model.channel) = 'google_paid_ads' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%brand%' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%search%' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) NOT ILIKE '%non%'
                THEN 'search-brand'
            WHEN COALESCE(a.channel,b.channel,final_heap_model.channel) = 'google_paid_ads' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%search%'
                THEN 'search-nonbrand'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign)  ILIKE '%prosp%'
                THEN 'prospecting'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign)  ILIKE '%retarget%'
                OR COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign)  ILIKE '%rtg%'
                OR COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%remarket%'
                THEN 'retargeting'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign)  ILIKE '%brand%'
                THEN 'branding'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'Full Video_Awareness'
                THEN 'branding'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'Full Video'
                THEN 'branding'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB - Website Visitors L60 - Demo Page  - Static'
                THEN 'retargeting'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB+-+Website+Visitors+L60+-+Demo+Page++-+Static'
                THEN 'retargeting'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB - Job Titles - Conversation Ads - NA'
                THEN 'prospecting'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'KB - Target List - Conversation Ads - NA'
                THEN 'prospecting'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'Website Conversions - Jan 19th - Non list'
                THEN 'prospecting'
            WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'Website conversions - Jan 19, 2021'
                THEN 'prospecting'
            ELSE 'other'
            END as campaign_type,
        COALESCE(a.clicks,b.clicks,0) AS clicks,
        COALESCE(a.impressions,b.impressions,0) AS impressions,
        COALESCE(a.conversions,b.conversions,0) AS conversions,
        COALESCE(a.amount_usd,b.amount_usd,0) AS spend,
        COALESCE(attribution_uniques,0) AS uniques,
        COALESCE(attribution_demo_booked,0) AS demos_booked,
        COALESCE(attribution_demo_completed,0) AS demos_complited,
        COALESCE(attribution_sqo,0) AS sqos,
        COALESCE(attribution_closed_won,0) AS closed
    FROM final_heap_model
             FULL OUTER JOIN (SELECT * FROM all_platform_data WHERE channel IN ('linkedin_paid_ads','facebook_paid_ads')) a
                             ON a.day::date = final_heap_model.period::date
                                 AND a.campaign_name = final_heap_model.campaign
             FULL OUTER JOIN (SELECT * FROM all_platform_data WHERE channel IN ('google_paid_ads')) b
                             ON b.day::date = final_heap_model.period::date
                                 AND b.campaign_id::text = final_heap_model.campaign::text
    ORDER BY 1 DESC,2,4 DESC
)

SELECT *
FROM final




