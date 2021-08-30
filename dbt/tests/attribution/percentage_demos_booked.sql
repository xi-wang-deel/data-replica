{{config(
    tags = ["attribution_model"]
)}}

SELECT
    PERIOD,
    SUM(CASE WHEN CATEGORY = 'inbound_demos_booked' THEN total ELSE NULL END) * 1.0 /
    SUM(CASE WHEN CATEGORY = 'inbound_demo_form_submissions' THEN total ELSE NULL END) AS percentage
--FROM DEV_TRANSFORMATION.DBT_SALESFORCE.STG_INBOUND_GTM_FUNNEL
FROM {{ref('stg_inbound_gtm_funnel')}}
WHERE
    PERIOD >= '2021-07-01' AND PERIOD < CURRENT_DATE   -- TODO only yesterday?

GROUP BY 1
HAVING percentage < 0.6
ORDER BY 1 DESC

