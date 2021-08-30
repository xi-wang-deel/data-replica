{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

WITH stg_inbound_gtm_funnel AS(
    SELECT *
    --FROM DEV_TRANSFORMATION.DBT_SALESFORCE.STG_INBOUND_GTM_FUNNEL
    FROM {{ref('stg_inbound_gtm_funnel')}}
),

stg_paid_campaign_day_aggr AS(
    SELECT
        DAY,
        CHANNEL,
        SUM(AMOUNT_USD) AS ad_spend_usd
    FROM {{ref('stg_paid_campaign_day_aggr')}}
    --FROM DEV_TRANSFORMATION.DBT_ATTRIBUTION.STG_PAID_CAMPAIGN_DAY_AGGR
    GROUP BY 1,2
    ORDER BY 1 DESC
),

attribution_whole_funnel AS(
    SELECT
        PERIOD,
        CHANNEL,
        CATEGORY,
        SUM(OCCURENCES) as OCCURENCES
    --FROM DEV_TRANSFORMATION.DBT_ATTRIBUTION.ATTRIBUTION_WHOLE_FUNNEL
    FROM {{ref('attribution_whole_funnel')}}
    GROUP BY 1,2,3
    ORDER BY 1 DESC,3,2,4 DESC
),

other_only AS(
    SELECT
        PERIOD,
        CATEGORY,
        COALESCE(SUM(OCCURENCES),0) AS total,
        COALESCE(SUM(CASE WHEN channel = 'other' then OCCURENCES else null end),0) as other_total
    FROM attribution_whole_funnel
    GROUP BY 1,2
    ORDER BY 1 DESC
),

other_split_logic_applied AS(
    SELECT
        attribution_whole_funnel.period,
        attribution_whole_funnel.channel,
        attribution_whole_funnel.OCCURENCES AS attributed,
        (CASE
            WHEN stg_inbound_gtm_funnel.total IS NOT NULL THEN
                coalesce(stg_inbound_gtm_funnel.total,0) - coalesce(other_only.total,0) + coalesce(other_only.other_total,0)
            ELSE coalesce(other_only.other_total,0)
        END) * (attribution_whole_funnel.OCCURENCES * 1.0 / sum(attribution_whole_funnel.OCCURENCES) over(PARTITION BY attribution_whole_funnel.category, attribution_whole_funnel.period)) AS unattributed,
        (attribution_whole_funnel.OCCURENCES +
        ((CASE
            WHEN stg_inbound_gtm_funnel.total IS NOT NULL THEN
                coalesce(stg_inbound_gtm_funnel.total,0) - coalesce(other_only.total,0) + coalesce(other_only.other_total,0)
            ELSE coalesce(other_only.other_total,0)
        END) * (attribution_whole_funnel.OCCURENCES * 1.0 / sum(attribution_whole_funnel.OCCURENCES) over(PARTITION BY attribution_whole_funnel.category, attribution_whole_funnel.period)))) as unattributed_and_attributed,
        attribution_whole_funnel.category,
        COALESCE(ad_spend_usd,0) AS ad_spend,
        attribution_whole_funnel.OCCURENCES * 1.0 / sum(attribution_whole_funnel.OCCURENCES) over(PARTITION BY attribution_whole_funnel.category, attribution_whole_funnel.period) share_chan_day,
        coalesce(other_only.total,0) as heap_total,
        COALESCE(other_only.other_total,0) as heap_other_total,
        stg_inbound_gtm_funnel.total as sf_total,
        CASE
            WHEN stg_inbound_gtm_funnel.total IS NOT NULL THEN stg_inbound_gtm_funnel.total - coalesce(other_only.total,0) + coalesce(other_only.other_total,0)
            ELSE coalesce(other_only.other_total,0)
        END as other_total

    FROM attribution_whole_funnel
    JOIN other_only ON other_only.period=attribution_whole_funnel.period and other_only.category=attribution_whole_funnel.category
    LEFT JOIN stg_inbound_gtm_funnel ON stg_inbound_gtm_funnel.period = attribution_whole_funnel.period AND stg_inbound_gtm_funnel.ATTRIBUTION_CATEGORY = attribution_whole_funnel.category
    LEFT JOIN stg_paid_campaign_day_aggr ON stg_paid_campaign_day_aggr.day = attribution_whole_funnel.period AND stg_paid_campaign_day_aggr.channel = attribution_whole_funnel.channel
    WHERE attribution_whole_funnel.channel != 'other'
    AND attribution_whole_funnel.PERIOD = '2021-08-16'
)

SELECT
    PERIOD,
    CATEGORY,
    CHANNEL,
    attributed,
    ROUND(unattributed,1) AS unattributed,
    ROUND(unattributed_and_attributed,1) as unattributed_and_attributed
FROM other_split_logic_applied
ORDER BY 1 DESC, 2, 3