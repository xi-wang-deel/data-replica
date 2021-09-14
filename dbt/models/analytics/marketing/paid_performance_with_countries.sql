{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

WITH final_heap_model AS(
    SELECT *
    --FROM TRANSFORMATION.DBT_ATTRIBUTION.ATTRIBUTION_WHOLE_FUNNEL_PIVOT
    FROM {{ref('attribution_whole_funnel_countries')}}
    WHERE
        period >= '2021-06-01'
        AND channel IN ('facebook_paid_ads','bing_paid_ads')--,'linkedin_paid_ads','google_paid_ads')
    ORDER BY 1 DESC
),

all_platform_data AS(
    SELECT *
    --FROM TRANSFORMATION.DBT_ATTRIBUTION.STG_PAID_CAMPAIGN_DAY_AGGR
    FROM {{ref('stg_paid_campaign_day_country_aggr')}}
    WHERE day >= '2021-06-01'
),

final AS(
    SELECT
        COALESCE(a.day,b.day,final_heap_model.period)::date AS day,
        COALESCE(a.country,b.country,final_heap_model.country) AS country,
        COALESCE(a.channel,b.channel,final_heap_model.channel) AS channel,
        COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign,'campaign_not_available') AS campaign,
        CASE
            WHEN COALESCE(a.channel,b.channel,final_heap_model.channel) = 'google_paid_ads' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%brand%' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%search%' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) NOT ILIKE '%non%'
                THEN 'search-brand'
            WHEN COALESCE(a.channel,b.channel,final_heap_model.channel) = 'google_paid_ads' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%search%'
                THEN 'search-nonbrand'
            WHEN COALESCE(a.channel,b.channel,final_heap_model.channel) = 'bing_paid_ads' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%brand%' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%search%' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) NOT ILIKE '%non%'
                THEN 'search-brand'
            WHEN COALESCE(a.channel,b.channel,final_heap_model.channel) = 'bing_paid_ads' AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%search%'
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
            CASE
                WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'no_name_provided' THEN 'not_matched'
                WHEN (COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%nam%' OR COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) LIKE '%NA%' OR COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) LIKE 'US%' OR COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) = 'RS_Prosp_FB_LAL1') AND COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) NOT ILIKE '%name%' THEN 'NAM'
                WHEN (COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%apac%' OR COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE 'SG%') THEN 'APAC'
                WHEN (COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%emea%' OR COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) LIKE '%EU%' OR COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) LIKE 'UK%' OR COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%baltic%') THEN 'EMEA'
                WHEN (COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%africa%' OR COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) LIKE '%SA%') THEN 'Africa'
                WHEN (COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%latam%' OR COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%brazil%' OR COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%mexico%') THEN 'LATAM'
                WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%ww%' THEN 'Worldwide'
                WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) ILIKE '%row%' THEN 'Rest of World'
                WHEN COALESCE(a.campaign_name,b.campaign_name,final_heap_model.campaign) IN (
                                    'RS+_FB_RTG_Top5OnSite',
                                    'FB_OOHTest_LAL_June2021+-+Version+B',
                                    'FB_OOHTest_LAL_June2021 - Version A',
                                    'RS _FB_RTG_Top5OnSite',
                                    'Full Video_Awareness',
                                    'FB_OOHTest_LAL_June2021+-+Version+C',
                                    'RfH-Conference_LI_2021',
                                    'RfH-Conference_FB_2021',
                                    'KB - Website Visitors L60 - Demo Page  - Static',
                                    'Full+Video_Awareness',
                                    'OOH+Test',
                                    'Tier2_Prospecting_Conversions',
                                    'KB - Discovery -Remarketing',
                                    'KB_Retargeting_Conversations_Ads',
                                    'RS_FB_RTG_Request',
                                    'RS_FB_RTG_EngagedPost',
                                    'Website conversions - Jan 19, 2021',
                                    'LI_OOHCreative-Test_June2021',
                                    'FB_OOHTest_LAL_June2021 - Version B',
                                    'FB_OOHTest_LAL_June2021 - Version D',
                                    'FB_OOHTest_LAL_June2021+-+Version+D',
                                    'Website Conversions - Jan 19th - Non list',
                                    'KB+-+Website+Visitors+L60+-+Demo+Page++-+Static',
                                    'Brand awareness - May 21, 2021',
                                    'FB_OOHTest_LAL_June2021',
                                    'FB_OOHTest_LAL_June2021 - Version C',
                                    'OOH+Test+Ad+Set')
                THEN 'Worldwide'
                ELSE 'not_matched'
            END AS campaign_region,
        COALESCE(a.clicks,b.clicks,0) AS clicks,
        COALESCE(a.impressions,b.impressions,0) AS impressions,
        COALESCE(a.amount_usd,b.amount_usd,0) AS spend,
        COALESCE(attribution_uniques,0) AS uniques,
        COALESCE(attribution_demo_booked,0) AS demos_booked,
        COALESCE(attribution_demo_completed,0) AS demos_complited,
        COALESCE(attribution_sqo,0) AS sqos,
        COALESCE(attribution_closed_won,0) AS closed
    FROM final_heap_model
             FULL OUTER JOIN (SELECT * FROM all_platform_data WHERE channel IN ('linkedin_paid_ads','facebook_paid_ads','bing_paid_ads')) a
                             ON a.day::date = final_heap_model.period::date
                                 AND a.campaign_name = final_heap_model.campaign
                                and a.country = final_heap_model.country
             FULL OUTER JOIN (SELECT * FROM all_platform_data WHERE channel IN ('google_paid_ads')) b
                             ON b.day::date = final_heap_model.period::date
                                 AND b.campaign_id::text = final_heap_model.campaign::text
    ORDER BY 1 DESC,2,4 DESC
)

SELECT
    DAY,
    COUNTRY,
    CHANNEL,
    CAMPAIGN,
    CAMPAIGN_TYPE,
    CASE
        WHEN CAMPAIGN_TYPE IN ('prospecting','search-brand','retargeting','search-nonbrand')
        THEN 'acquisition'
        WHEN CAMPAIGN_TYPE IN ('branding')
        THEN 'awareness'
        ELSE 'other'
    END AS CAMPAIGN_GROUP,
    CAMPAIGN_REGION,
    CLICKS,
    IMPRESSIONS,
    SPEND,
    UNIQUES,
    DEMOS_BOOKED,
    DEMOS_COMPLITED,
    SQOS,
    CLOSED
FROM final




