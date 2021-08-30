{{config(
    tags = ["attribution_model"]
)}}

WITH stg_inbound_gtm_funnel AS(
    SELECT
        PERIOD,
        DAYOFWEEK(PERIOD),
        TOTAL AS inbound_demos_booked,
        LAG(TOTAL,1) OVER (ORDER BY PERIOD) AS inbound_demos_booked_yesterday,
         TOTAL * 1.0 / LAG(TOTAL,1) OVER (ORDER BY PERIOD) as diff
    --FROM DEV_TRANSFORMATION.DBT_SALESFORCE.STG_INBOUND_GTM_FUNNEL
    FROM {{ref('stg_inbound_gtm_funnel')}}
    WHERE PERIOD > '2021-06-01' AND PERIOD < current_date -- TODO only yesterday?
    AND CATEGORY = 'inbound_demos_booked'
    AND DAYOFWEEK(PERIOD) != 6
    AND DAYOFWEEK(PERIOD) != 0
    ORDER BY 1 DESC
)

SELECT
    PERIOD,
    inbound_demos_booked,
    inbound_demos_booked_yesterday,
    diff
FROM stg_inbound_gtm_funnel
WHERE diff < 0.5