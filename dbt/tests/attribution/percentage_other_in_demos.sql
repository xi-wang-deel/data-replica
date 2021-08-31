{{config(
    tags = ["attribution_model"]
)}}

SELECT
    PERIOD,
    SUM(ATTRIBUTION_DEMO_BOOKED) AS all_demos,
    SUM(CASE WHEN CHANNEL = 'other' THEN ATTRIBUTION_DEMO_BOOKED END) AS other_demos,
    SUM(CASE WHEN CHANNEL = 'other' THEN ATTRIBUTION_DEMO_BOOKED END) *1.0 / NULLIF(SUM(ATTRIBUTION_DEMO_BOOKED),0) as percentage
--FROM DEV_TRANSFORMATION.DBT_ATTRIBUTION.ATTRIBUTION_WHOLE_FUNNEL_PIVOT
FROM {{ref('attribution_whole_funnel_pivot')}}
WHERE PERIOD = current_date - interval '1 days'
GROUP BY 1
HAVING percentage > 0.6
ORDER BY 1 DESC