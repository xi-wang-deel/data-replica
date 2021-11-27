{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with stg_paid_campaign_day_aggr AS(
    SELECT
        DAY,
        CHANNEL,
        SUM(SPEND) AS ad_spend_usd
    FROM {{ref('paid_performance')}}
    --FROM DEV_TRANSFORMATION.DBT_ATTRIBUTION.STG_PAID_CAMPAIGN_DAY_AGGR
    WHERE CAMPAIGN_GROUP in ('acquisition','other')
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
        coalesce(other_only.other_total,0) * (attribution_whole_funnel.OCCURENCES * 1.0 / sum(attribution_whole_funnel.OCCURENCES) over(PARTITION BY attribution_whole_funnel.category, attribution_whole_funnel.period)) AS unattributed,
        (attribution_whole_funnel.OCCURENCES + ((coalesce(other_only.other_total,0)) * (attribution_whole_funnel.OCCURENCES * 1.0 / sum(attribution_whole_funnel.OCCURENCES) over(PARTITION BY attribution_whole_funnel.category, attribution_whole_funnel.period)))) as unattributed_and_attributed,
        attribution_whole_funnel.category,
        COALESCE(ad_spend_usd,0) AS ad_spend,
        attribution_whole_funnel.OCCURENCES * 1.0 / sum(attribution_whole_funnel.OCCURENCES) over(PARTITION BY attribution_whole_funnel.category, attribution_whole_funnel.period) share_chan_day,
        coalesce(other_only.total,0) as heap_total,
        coalesce(other_only.other_total,0) as other_total

    FROM
        attribution_whole_funnel
        JOIN other_only
            ON other_only.period=attribution_whole_funnel.period
            and other_only.category=attribution_whole_funnel.category
        LEFT JOIN stg_paid_campaign_day_aggr
            ON stg_paid_campaign_day_aggr.day = attribution_whole_funnel.period
            AND stg_paid_campaign_day_aggr.channel = attribution_whole_funnel.channel
            and other_only.category = 'attribution_uniques'
    WHERE attribution_whole_funnel.channel != 'other'
)

--pivot
SELECT
    PERIOD,
    CHANNEL,
    sum(case when category = 'attribution_uniques' then ROUND(unattributed_and_attributed,1) else 0 end) as attribution_uniques,
    sum(case when category = 'attribution_demo_booked' then ROUND(unattributed_and_attributed,1) else 0 end) as attribution_demo_booked,
    sum(case when category = 'attribution_demo_completed' then ROUND(unattributed_and_attributed,1) else 0 end) as attribution_demo_completed,
    sum(case when category = 'attribution_sqo' then ROUND(unattributed_and_attributed,1) else 0 end) as attribution_sqo,
    sum(case when category = 'attribution_closed_won' then ROUND(unattributed_and_attributed,1) else 0 end) as attribution_closed_won,
    sum(case when category = 'attribution_uniques' then ad_spend else 0 end) as ad_spend
FROM other_split_logic_applied
group by
    period,
    channel
ORDER BY 1 DESC, 2