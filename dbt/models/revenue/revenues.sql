{{config({
    "materialized": "table",
    "database": "analytics",
    "schema": "revenue"
  })
}}

WITH revenue_union AS (
    SELECT * FROM {{ref('saas_fees')}}
    --UNION ALL
    --SELECT * FROM {{ref('fx_pay_in_spread')}}
)

SELECT *
FROM revenue_union


