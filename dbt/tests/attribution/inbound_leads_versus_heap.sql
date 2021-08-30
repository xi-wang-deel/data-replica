{{config(
    tags = ["attribution_model"]
)}}

WITH stg_inbound_gtm_funnel AS (
    SELECT *
    --FROM DEV_TRANSFORMATION.DBT_SALESFORCE.STG_INBOUND_GTM_FUNNEL
    FROM {{ref('stg_inbound_gtm_funnel')}}
    WHERE CATEGORY = 'inbound_demos_booked'
    AND PERIOD > '2021-07-01' AND PERIOD < CURRENT_DATE  -- TODO only yesterday?
),

attribution_demo_booked AS(
    SELECT
        PERIOD,
        SUM(OCCURENCES) as inbound_demos_heap
    --FROM DEV_TRANSFORMATION.DBT_ATTRIBUTION.ATTRIBUTION_DEMO_BOOKED
    FROM {{ref('attribution_demo_booked')}}
    WHERE PERIOD > '2021-07-01' AND PERIOD < CURRENT_DATE  -- TODO only yesterday?
    GROUP BY 1
    ORDER BY 1 DESC
)

SELECT
    stg_inbound_gtm_funnel.PERIOD,
    SUM(total) AS inbound_demos_sf,
    SUM(inbound_demos_heap) AS inbound_demos_heap,
    SUM(inbound_demos_heap) * 1.0 / SUM(total) as percentage
FROM stg_inbound_gtm_funnel
LEFT JOIN attribution_demo_booked USING (PERIOD)
GROUP BY 1
HAVING percentage < 0.4
ORDER BY 1 DESC