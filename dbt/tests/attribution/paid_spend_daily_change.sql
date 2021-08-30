{{config(
    tags = ["attribution_model"]
)}}

WITH stg_paid_campaign_day_aggr AS (
    SELECT DAY,
           CHANNEL,
           SUM(AMOUNT_USD) as spend
    --FROM DEV_TRANSFORMATION.DBT_ATTRIBUTION.STG_PAID_CAMPAIGN_DAY_AGGR
    FROM {{ref('stg_paid_campaign_day_aggr')}}
    WHERE
        DAY > '2021-07-01' AND DAY < current_date   -- TODO only yesterday?
    GROUP BY 1, 2
    ORDER BY 1 DESC
),

lag_added AS(
    SELECT
        DAY,
        CHANNEL,
        spend,
        LAG(spend,1) OVER (PARTITION BY CHANNEL ORDER BY DAY) AS spend_yesterday,
        spend * 1.0 / NULLIF(LAG(spend,1) OVER (PARTITION BY CHANNEL ORDER BY DAY),0) AS diff
    FROM stg_paid_campaign_day_aggr
    WHERE
        DAY > '2021-07-01' AND DAY < current_date -- TODO only yesterday?
    ORDER BY 1 DESC
)

SELECT
    DAY,
    CHANNEL,
    spend,
    spend_yesterday,
    diff
FROM lag_added
WHERE
    (diff > 3 OR diff < 0.2)
